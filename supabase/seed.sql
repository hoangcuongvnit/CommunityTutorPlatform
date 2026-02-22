-- ============================================================
-- SEED: Local development test data
-- Run automatically by `supabase start` (or `supabase db reset`)
-- ============================================================

-- ── Storage Buckets ──────────────────────────────────────────
INSERT INTO storage.buckets (id, name, public)
VALUES
  ('public-avatars',       'public-avatars',       TRUE),
  ('private-certificates', 'private-certificates', FALSE)
ON CONFLICT (id) DO NOTHING;

-- Storage RLS: public-avatars readable by everyone
CREATE POLICY "public-avatars anon select"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'public-avatars');

CREATE POLICY "public-avatars auth insert"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'public-avatars');

-- ── Test Tutor Account ───────────────────────────────────────
-- Email: tutor@test.com / Password: password123
-- (Created via Supabase auth, profile inserted by trigger)
DO $$
DECLARE
  v_tutor_id UUID;
BEGIN
  -- Insert into auth.users directly for local seed
  INSERT INTO auth.users (
    id, email, encrypted_password, email_confirmed_at,
    raw_user_meta_data, created_at, updated_at,
    aud, role
  ) VALUES (
    'aaaaaaaa-0000-0000-0000-000000000001',
    'tutor@test.com',
    crypt('password123', gen_salt('bf')),
    NOW(),
    '{"role": "tutor", "full_name": "Nguyen Van Tutor"}'::jsonb,
    NOW(), NOW(),
    'authenticated', 'authenticated'
  ) ON CONFLICT (id) DO NOTHING;

  v_tutor_id := 'aaaaaaaa-0000-0000-0000-000000000001';

  -- Profile (handle_new_user trigger may already do this)
  INSERT INTO public.profiles (id, role, full_name)
  VALUES (v_tutor_id, 'tutor', 'Nguyen Van Tutor')
  ON CONFLICT (id) DO NOTHING;

  -- Tutor metadata
  INSERT INTO public.tutor_metadata (
    id, subjects, grades, bio, location_json, schedule_json, is_verified, rating
  ) VALUES (
    v_tutor_id,
    ARRAY['Mathematics', 'Physics'],
    ARRAY['Grade 10', 'Grade 11', 'Grade 12'],
    'Experienced Math and Physics tutor with 5 years of teaching. Specialises in helping students who struggle with calculus and mechanics.',
    '{"city": "Ho Chi Minh", "district": "Quan Binh Thanh", "ward": "Ward 12", "mode": ["online", "offline"]}'::jsonb,
    '[{"day": "Monday", "slots": [{"start": "08:00", "end": "12:00"}]}, {"day": "Saturday", "slots": [{"start": "14:00", "end": "18:00"}]}]'::jsonb,
    TRUE,
    4.8
  ) ON CONFLICT (id) DO NOTHING;
END $$;

-- ── Test Student Account ─────────────────────────────────────
-- Email: student@test.com / Password: password123
DO $$
DECLARE
  v_student_id UUID;
BEGIN
  INSERT INTO auth.users (
    id, email, encrypted_password, email_confirmed_at,
    raw_user_meta_data, created_at, updated_at,
    aud, role
  ) VALUES (
    'bbbbbbbb-0000-0000-0000-000000000002',
    'student@test.com',
    crypt('password123', gen_salt('bf')),
    NOW(),
    '{"role": "student", "full_name": "Tran Thi Student"}'::jsonb,
    NOW(), NOW(),
    'authenticated', 'authenticated'
  ) ON CONFLICT (id) DO NOTHING;

  v_student_id := 'bbbbbbbb-0000-0000-0000-000000000002';

  INSERT INTO public.profiles (id, role, full_name)
  VALUES (v_student_id, 'student', 'Tran Thi Student')
  ON CONFLICT (id) DO NOTHING;
END $$;

-- ── Test Learning Request ────────────────────────────────────
INSERT INTO public.learning_requests (
  id, student_id, subject, grade, requirements, location_json, budget, status
) VALUES (
  'cccccccc-0000-0000-0000-000000000003',
  'bbbbbbbb-0000-0000-0000-000000000002',
  'Mathematics',
  'Grade 11',
  'I am struggling with calculus derivatives and integration. I need a patient tutor who can explain from basics. Available on weekends.',
  '{"district": "Quan Binh Thanh", "ward": "Ward 12", "mode_preference": "offline"}'::jsonb,
  200000,
  'open'
) ON CONFLICT (id) DO NOTHING;

-- ── Test Match (pending invitation) ─────────────────────────
INSERT INTO public.matches (
  id, request_id, tutor_id, status, ai_reason
) VALUES (
  'dddddddd-0000-0000-0000-000000000004',
  'cccccccc-0000-0000-0000-000000000003',
  'aaaaaaaa-0000-0000-0000-000000000001',
  'pending',
  'Strong match: tutor specialises in calculus and is in the same district.'
) ON CONFLICT (id) DO NOTHING;
