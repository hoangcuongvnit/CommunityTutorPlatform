# Implementation Roadmap: AI-Powered Tutor Matching Platform

This document contains a sequence of structured prompts for GitHub Copilot (Claude model) to build the "Black Box" tutor matching system. 

## Strategy: Modular Development
Follow these steps in order. Before each step, ensure you have the relevant files open in VS Code so Copilot can reference them using the `#file` command.

---

## Step 1: Secure Database Architecture (Supabase SQL)
**Goal:** Create a secure, privacy-first database with Row Level Security (RLS).

**Prompt:**
> "I need a PostgreSQL schema for a privacy-first Tutor Matching platform on Supabase. 
> Please generate the SQL for the following tables:
> 1. `profiles`: (id, role, full_name, avatar_url, created_at).
> 2. `tutor_metadata`: (id, subjects[], grades[], location_json, bio, schedule_json, is_verified). Linked to `profiles.id`.
> 3. `learning_requests`: (id, student_id, subject, grade, requirements, location_json, budget, status).
> 4. `matches`: (id, request_id, tutor_id, status ['pending', 'accepted', 'rejected', 'connected'], created_at).
>
> **Crucial:** Implement strict **Row Level Security (RLS)** policies:
> - Tutors can only read/write their own metadata.
> - Students can only read/write their own requests.
> - The `matches` table should only allow a tutor to see a match if the system has invited them.
> - No public read access for any table."

---

## Step 2: Intelligent Matching Engine (Edge Function)
**Goal:** Build the TypeScript logic to pair students with tutors using SQL and AI.

**Prompt:**
> "Create a Supabase Edge Function in TypeScript called `match-engine`. 
> Logic:
> 1. Triggered via a Webhook when a new `learning_request` is inserted.
> 2. Hard Filter: Use a SQL query to find tutors in `tutor_metadata` who match the request's 'Subject' and 'Location'.
> 3. Soft Filter (AI): Pass the Top 10 hard-matched tutors and the student's requirements to OpenAI (gpt-4o-mini). 
> 4. Prompt for AI: 'Analyze these tutor bios against the student's needs. Return a JSON list of the top 3 IDs with a brief reason.'
> 5. Database Update: Insert these 3 tutors into the `matches` table with status 'pending'.
> 6. Output: A success message and the list of invited tutor IDs."

---

## Step 3: Flutter Foundation & Secure Auth
**Goal:** Set up the Flutter app with Supabase and Clean Architecture.

**Prompt:**
> "Help me set up the foundation for a Flutter app using `supabase_flutter`.
> 1. Create a `SupabaseService` class using the Singleton pattern.
> 2. Implement `signIn` and `signUp` methods.
> 3. Implement a `TutorProfileService` that fetches the current user's metadata from `tutor_metadata`.
> 4. Use `Provider` or `Bloc` for state management.
> 5. Ensure all data access respects the RLS policies defined in Step 1."

---

## Step 4: Secure Media Handling (Flutter & Storage)
**Goal:** Image compression and private storage for certificates.

**Prompt:**
> "Write a Flutter utility class for image handling:
> 1. Use `image_picker` to select a photo.
> 2. Use `flutter_image_compress` to convert it to WebP and reduce file size below 300KB.
> 3. Implement a method `uploadCertificate` that uploads the file to the 'private-certificates' bucket in Supabase.
> 4. Implement a method `uploadAvatar` that uploads to the 'public-avatars' bucket.
> 5. Ensure the file path is saved to the user's metadata in the database."

---

## Step 5: Real-time Match Notifications (FCM + Streams)
**Goal:** Notify tutors when they have been matched.

**Prompt:**
> "I need to implement real-time match invitations in the Flutter app.
> 1. Set up a `Stream` listener for the `matches` table filtered by the `current_user_id`.
> 2. When a new record with status 'pending' is detected, show a local notification or a UI 'Match Invitation' card.
> 3. Integrate **Firebase Cloud Messaging (FCM)**. Write a snippet for a Supabase Edge Function that sends a push notification via FCM to a specific `tutor_id` when a match is created."

---

## Step 6: Student Request Portal (Next.js)
**Goal:** A simple, fast web form for students to submit needs.

**Prompt:**
> "Create a Next.js (App Router) page for students to submit a tutor request.
> 1. Use a multi-step form (Subject -> Grade/Location -> Details).
> 2. Use **Zod** for form validation.
> 3. Use **Server Actions** to insert the data into the Supabase `learning_requests` table.
> 4. Style it with **Tailwind CSS** and **shadcn/ui** for a clean, professional community look.
> 5. Ensure the form is anonymous (no login required initially, or use Supabase Anonymous Auth)."

---

## Step 7: System Maintenance & Keep-Alive
**Goal:** Prevent the Supabase Free Tier from pausing.

**Prompt:**
> "Create a GitHub Action workflow file `.github/workflows/keep_alive.yml`.
> 1. Schedule the action to run every 24 hours (cron).
> 2. Use `curl` to send a simple authenticated request to the Supabase API to keep the database active.
> 3. Securely use secrets for `SUPABASE_URL` and `SUPABASE_ANON_KEY`."