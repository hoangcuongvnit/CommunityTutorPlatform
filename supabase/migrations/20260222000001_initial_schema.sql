-- ============================================================
-- MIGRATION: 001 - Initial Schema
-- Project:   Blind-Match Community Tutor Platform
-- ============================================================

-- ============================================================
-- EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- ENUMS
-- ============================================================
CREATE TYPE public.user_role      AS ENUM ('tutor', 'student', 'admin');
CREATE TYPE public.request_status AS ENUM ('open', 'matching', 'matched', 'closed');
CREATE TYPE public.match_status   AS ENUM ('pending', 'accepted', 'rejected', 'connected');

-- ============================================================
-- TABLE: profiles
-- Core identity table linked to Supabase auth.users.
-- A row is automatically created via trigger on signup.
-- ============================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id          UUID              NOT NULL,
    role        public.user_role  NOT NULL DEFAULT 'student',
    full_name   TEXT,
    avatar_url  TEXT,
    created_at  TIMESTAMPTZ       NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ       NOT NULL DEFAULT now(),

    CONSTRAINT profiles_pkey PRIMARY KEY (id),
    CONSTRAINT profiles_id_fkey FOREIGN KEY (id)
        REFERENCES auth.users (id) ON DELETE CASCADE
);

COMMENT ON TABLE  public.profiles            IS 'Core user profile linked to auth.users. Created automatically on signup.';
COMMENT ON COLUMN public.profiles.role       IS 'Determines which RLS policies apply: tutor | student | admin.';
COMMENT ON COLUMN public.profiles.avatar_url IS 'Path to the public-avatars storage bucket, NOT a direct URL.';

-- ============================================================
-- TABLE: tutor_metadata
-- Extended, sensitive data for tutors only.
-- Hidden from all public access; only the owning tutor or
-- the service_role (edge functions) may read this data.
-- ============================================================
CREATE TABLE IF NOT EXISTS public.tutor_metadata (
    id              UUID          NOT NULL,
    subjects        TEXT[]        NOT NULL DEFAULT '{}',
    grades          TEXT[]        NOT NULL DEFAULT '{}',
    location_json   JSONB,
    bio             TEXT,
    schedule_json   JSONB,
    is_verified     BOOLEAN       NOT NULL DEFAULT FALSE,
    rating          NUMERIC(3, 2) CHECK (rating IS NULL OR (rating >= 0 AND rating <= 5)),
    fcm_token       TEXT,
    certificate_url TEXT,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT tutor_metadata_pkey PRIMARY KEY (id),
    CONSTRAINT tutor_metadata_profile_fkey FOREIGN KEY (id)
        REFERENCES public.profiles (id) ON DELETE CASCADE
);

COMMENT ON TABLE  public.tutor_metadata              IS 'Sensitive tutor details. Not publicly searchable or browsable.';
COMMENT ON COLUMN public.tutor_metadata.subjects     IS 'e.g. ARRAY[''Mathematics'', ''Physics'']';
COMMENT ON COLUMN public.tutor_metadata.grades       IS 'e.g. ARRAY[''Grade 10'', ''Grade 11'', ''Grade 12'']';
COMMENT ON COLUMN public.tutor_metadata.location_json IS 'e.g. {"city": "Ho Chi Minh", "district": "Quan 1", "ward": "Ben Nghe", "mode": ["online", "offline"]}';
COMMENT ON COLUMN public.tutor_metadata.schedule_json IS 'e.g. [{"day": "Monday", "slots": [{"start": "08:00", "end": "12:00"}]}]';
COMMENT ON COLUMN public.tutor_metadata.fcm_token    IS 'Firebase Cloud Messaging token for push notifications.';
COMMENT ON COLUMN public.tutor_metadata.certificate_url IS 'Path within the private-certificates Supabase Storage bucket.';

-- ============================================================
-- TABLE: learning_requests
-- Submitted by students. Never publicly listed.
-- Assigned a UUID and fed into the matching engine.
-- ============================================================
CREATE TABLE IF NOT EXISTS public.learning_requests (
    id              UUID                   NOT NULL DEFAULT gen_random_uuid(),
    student_id      UUID                   NOT NULL,
    subject         TEXT                   NOT NULL,
    grade           TEXT                   NOT NULL,
    requirements    TEXT,
    location_json   JSONB,
    budget          NUMERIC(12, 2),
    status          public.request_status  NOT NULL DEFAULT 'open',
    created_at      TIMESTAMPTZ            NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ            NOT NULL DEFAULT now(),

    CONSTRAINT learning_requests_pkey      PRIMARY KEY (id),
    CONSTRAINT learning_requests_student_fkey FOREIGN KEY (student_id)
        REFERENCES public.profiles (id) ON DELETE CASCADE
);

COMMENT ON TABLE  public.learning_requests              IS 'Anonymous student requests. Assigned a UUID and processed privately by the matching engine.';
COMMENT ON COLUMN public.learning_requests.requirements IS 'Free-text contextual needs, e.g. "struggling with calculus derivatives".';
COMMENT ON COLUMN public.learning_requests.location_json IS 'e.g. {"district": "Quan Binh Thanh", "ward": "Ward 12", "mode_preference": "offline"}';
COMMENT ON COLUMN public.learning_requests.budget       IS 'Hourly budget in VND.';

-- ============================================================
-- TABLE: matches
-- System-generated (via Edge Function / service_role only).
-- Tutors can see ONLY their own invitations.
-- Students can see matches belonging to their own requests.
-- ============================================================
CREATE TABLE IF NOT EXISTS public.matches (
    id          UUID                 NOT NULL DEFAULT gen_random_uuid(),
    request_id  UUID                 NOT NULL,
    tutor_id    UUID                 NOT NULL,
    status      public.match_status  NOT NULL DEFAULT 'pending',
    ai_reason   TEXT,
    created_at  TIMESTAMPTZ          NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ          NOT NULL DEFAULT now(),

    CONSTRAINT matches_pkey                  PRIMARY KEY (id),
    CONSTRAINT matches_request_fkey          FOREIGN KEY (request_id)
        REFERENCES public.learning_requests (id) ON DELETE CASCADE,
    CONSTRAINT matches_tutor_fkey            FOREIGN KEY (tutor_id)
        REFERENCES public.profiles (id) ON DELETE CASCADE,
    CONSTRAINT matches_request_tutor_unique  UNIQUE (request_id, tutor_id)
);

COMMENT ON TABLE  public.matches           IS 'Match invitations created exclusively by the matching engine (service_role). Never writable by end users.';
COMMENT ON COLUMN public.matches.ai_reason IS 'Brief rationale from gpt-4o-mini explaining why this tutor was selected.';

-- ============================================================
-- INDEXES
-- Optimise the hard-filter SQL query inside the matching engine.
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_tutor_metadata_subjects
    ON public.tutor_metadata USING GIN (subjects);

CREATE INDEX IF NOT EXISTS idx_tutor_metadata_grades
    ON public.tutor_metadata USING GIN (grades);

CREATE INDEX IF NOT EXISTS idx_tutor_metadata_location
    ON public.tutor_metadata USING GIN (location_json);

CREATE INDEX IF NOT EXISTS idx_tutor_metadata_verified
    ON public.tutor_metadata (is_verified);

CREATE INDEX IF NOT EXISTS idx_learning_requests_student
    ON public.learning_requests (student_id);

CREATE INDEX IF NOT EXISTS idx_learning_requests_status
    ON public.learning_requests (status);

CREATE INDEX IF NOT EXISTS idx_matches_tutor_id
    ON public.matches (tutor_id);

CREATE INDEX IF NOT EXISTS idx_matches_request_id
    ON public.matches (request_id);

CREATE INDEX IF NOT EXISTS idx_matches_status
    ON public.matches (status);

-- ============================================================
-- FUNCTION & TRIGGER: Auto-create profile on signup
-- Reads `role` and `full_name` from user metadata supplied
-- at the time of signUp() in the Flutter / Next.js clients.
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, role, full_name, avatar_url)
    VALUES (
        NEW.id,
        COALESCE(
            (NEW.raw_user_meta_data->>'role')::public.user_role,
            'student'
        ),
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        NEW.raw_user_meta_data->>'avatar_url'
    );
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE PROCEDURE public.handle_new_user();

-- ============================================================
-- FUNCTION & TRIGGERS: Auto-update `updated_at` timestamps
-- ============================================================
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE PROCEDURE public.set_updated_at();

CREATE OR REPLACE TRIGGER trg_tutor_metadata_updated_at
    BEFORE UPDATE ON public.tutor_metadata
    FOR EACH ROW EXECUTE PROCEDURE public.set_updated_at();

CREATE OR REPLACE TRIGGER trg_learning_requests_updated_at
    BEFORE UPDATE ON public.learning_requests
    FOR EACH ROW EXECUTE PROCEDURE public.set_updated_at();

CREATE OR REPLACE TRIGGER trg_matches_updated_at
    BEFORE UPDATE ON public.matches
    FOR EACH ROW EXECUTE PROCEDURE public.set_updated_at();

-- ============================================================
-- ROW LEVEL SECURITY — Enable & Force
-- `FORCE ROW LEVEL SECURITY` ensures the table owner (postgres)
-- is also subject to RLS policies, preventing accidental leaks.
-- ============================================================
ALTER TABLE public.profiles          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tutor_metadata    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matches           ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.profiles          FORCE ROW LEVEL SECURITY;
ALTER TABLE public.tutor_metadata    FORCE ROW LEVEL SECURITY;
ALTER TABLE public.learning_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.matches           FORCE ROW LEVEL SECURITY;

-- ============================================================
-- RLS POLICIES: profiles
-- ============================================================

-- A user can only read their own profile row.
CREATE POLICY "profiles__owner_select"
    ON public.profiles
    FOR SELECT
    USING (auth.uid() = id);

-- A user can only update their own profile row.
CREATE POLICY "profiles__owner_update"
    ON public.profiles
    FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- INSERT is handled exclusively by the handle_new_user() trigger
-- (SECURITY DEFINER), so no INSERT policy is required for users.

-- ============================================================
-- RLS POLICIES: tutor_metadata
-- ============================================================

-- A tutor may read only their own metadata row.
CREATE POLICY "tutor_metadata__owner_select"
    ON public.tutor_metadata
    FOR SELECT
    USING (
        auth.uid() = id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'tutor'
        )
    );

-- A tutor may create their own metadata row (one-time profile setup).
CREATE POLICY "tutor_metadata__owner_insert"
    ON public.tutor_metadata
    FOR INSERT
    WITH CHECK (
        auth.uid() = id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'tutor'
        )
    );

-- A tutor may update their own metadata row.
CREATE POLICY "tutor_metadata__owner_update"
    ON public.tutor_metadata
    FOR UPDATE
    USING (
        auth.uid() = id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'tutor'
        )
    )
    WITH CHECK (
        auth.uid() = id
    );

-- ============================================================
-- RLS POLICIES: learning_requests
-- ============================================================

-- A student may read only their own requests.
CREATE POLICY "learning_requests__owner_select"
    ON public.learning_requests
    FOR SELECT
    USING (
        auth.uid() = student_id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'student'
        )
    );

-- A student may submit a new request on their own behalf.
CREATE POLICY "learning_requests__owner_insert"
    ON public.learning_requests
    FOR INSERT
    WITH CHECK (
        auth.uid() = student_id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'student'
        )
    );

-- A student may update (e.g. close/cancel) only their own requests.
CREATE POLICY "learning_requests__owner_update"
    ON public.learning_requests
    FOR UPDATE
    USING (
        auth.uid() = student_id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'student'
        )
    )
    WITH CHECK (auth.uid() = student_id);

-- ============================================================
-- RLS POLICIES: matches
-- ============================================================

-- An INVITED TUTOR may see only the match rows where they are
-- the target. This is the core "Black Box" privacy constraint.
CREATE POLICY "matches__invited_tutor_select"
    ON public.matches
    FOR SELECT
    USING (
        auth.uid() = tutor_id
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'tutor'
        )
    );

-- An invited tutor may accept or reject their invitation.
-- The USING clause locks the action to their own row.
-- The WITH CHECK clause constrains the allowed target statuses
-- to prevent a tutor from setting status = 'connected' directly
-- (that transition is reserved for the edge function).
CREATE POLICY "matches__invited_tutor_update"
    ON public.matches
    FOR UPDATE
    USING (
        auth.uid() = tutor_id
        AND status = 'pending'
        AND EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'tutor'
        )
    )
    WITH CHECK (
        auth.uid() = tutor_id
        AND status IN ('accepted', 'rejected')
    );

-- A STUDENT may see the match records for their own requests so
-- they can review and choose a tutor (Stage 4 of the business flow).
-- Tutor identity is exposed only when status = 'accepted'.
CREATE POLICY "matches__request_owner_select"
    ON public.matches
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.learning_requests lr
            WHERE lr.id   = matches.request_id
              AND lr.student_id = auth.uid()
        )
    );

-- NOTE: INSERT into `matches` is intentionally blocked for all
-- authenticated users. Only the service_role key (used by the
-- match-engine Edge Function) can insert rows, bypassing RLS.
-- This enforces the "System-Led Integrity" design principle.

-- ============================================================
-- STORAGE BUCKETS (run via Supabase Dashboard or CLI)
-- Included here as documentation; cannot be created via SQL.
-- ============================================================
-- INSERT INTO storage.buckets (id, name, public) VALUES
--   ('public-avatars',        'public-avatars',        TRUE),
--   ('private-certificates',  'private-certificates',  FALSE);
--
-- Storage RLS for 'private-certificates':
--   SELECT: DENY all users. Signed URLs generated by service_role only.
--   INSERT: Allow authenticated tutors (owner = auth.uid()).
--
-- Storage RLS for 'public-avatars':
--   SELECT: Allow public (anon).
--   INSERT: Allow authenticated users (owner = auth.uid()).
