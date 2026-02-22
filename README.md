# Detailed Project Blueprint: "Blind-Match" Community Tutor Platform

## 1. Executive Summary
This non-profit project aims to revolutionize the tutor-student connection by removing the "marketplace" noise. It replaces public scrolling with a privacy-centric, system-automated matching service. It is designed to be highly secure, completely private, and cost-neutral ($0/month) for the community.

---

## 2. The Core Philosophy (Business Logic)
Unlike traditional platforms, this system operates as a **"Black Box"**:
- **Zero Public Visibility:** No one can browse a list of tutors or students. This prevents data scraping, unwanted solicitations, and ensures professional safety.
- **Privacy-First Matching:** Personal identities and contact details are hidden by default. They are only revealed at the very last step of a successful match.
- **System-Led Integrity:** The system acts as the "Grandmaster," ensuring that only qualified tutors receive relevant opportunities.

---

## 3. Detailed Business Process (Nghiệp Vụ)

### Stage 1: Secure Tutor Onboarding
- **Profile Creation:** Tutors provide subjects, grade levels, tutoring mode (online/offline), location, and available time slots.
- **Verification (The Trust Layer):** Tutors must upload identity proof and academic credentials.
- **Privacy Status:** All data is encrypted and hidden behind Supabase Row Level Security (RLS). Even if a tutor is "Active," their profile is not searchable.

### Stage 2: Anonymous Student Requesting
- **Requirement Submission:** Students (or parents) fill out a form:
  - **Hard Criteria:** Subject, Grade, Location (District/Ward), Budget, Schedule.
  - **Contextual Criteria:** Learning goals, current student level, specific struggles.
- **Anonymity:** The request is assigned a unique ID. It is never "posted" publicly.

### Stage 3: The Intelligent Matching Engine (The Core Logic)
The system performs a two-tier matching process:
1.  **Level 1 (Hard Match - SQL):**
    - Filters tutors who match the **Subject + Location + Schedule**.
    - Excludes tutors with low ratings or pending verifications.
2.  **Level 2 (Soft Match - AI):**
    - The `gpt-4o-mini` model analyzes the student’s specific struggles against the tutor’s "Bio/Experience" to find the best pedagogical fit.
    - **Outcome:** The system selects the Top 3-5 most compatible tutors.

### Stage 4: "The Invitation" & Selection Flow
1.  **Targeted Notification:** Only the selected Top 5 tutors receive an **FCM Push Notification** on their Flutter app.
2.  **Limited Info Reveal:** Tutors see the môn học (subject), khu vực (area), and yêu cầu (requirements). They **DO NOT** see the student's name or phone number.
3.  **Tutor Acceptance:** Tutors click "Interested" or "Decline."
4.  **Student Review:** The student receives a notification: *"We found 3 tutors for you!"*
    - The student can view the tutors' verified badges, bios, and ratings.
    - The student selects their preferred tutor.

### Stage 5: Final Connection
- Only after the student selects a tutor does the system "unlock" the contact information (Phone/Zalo) for both parties.
- A private chat room or direct contact link is generated.

---

## 4. Technical Architecture Details

### A. Data Privacy & Security (Supabase Focus)
- **RLS (Row Level Security):** - `tutors` table: `SELECT` only allowed for `uid = auth.uid()` or `service_role`.
  - `matches` table: `SELECT` only allowed if `tutor_id = auth.uid()` AND match is in 'accepted' status.
- **Storage Protection:** The `certificates` bucket is marked as **Private**. Only the Admin Dashboard (using a service key) can generate a 60-second **Signed URL** to view the documents for verification.

### B. Intelligent Automation (AI & Functions)
- **Supabase Edge Functions (Deno/TypeScript):** - Triggered on `INSERT` into `student_requests`.
  - Orchestrates the SQL filter and the OpenAI API call.
- **OpenAI (gpt-4o-mini):** - Used for **Content Moderation** (detecting scams/profanity).
  - Used for **Semantic Matching** (matching "Math enthusiast" with "Advanced Calculus tutor").

### C. Mobile App Experience (Flutter)
- **Real-time State:** Uses `StreamBuilder` to listen for new "Match Invitations."
- **Efficiency:** Images (Avatars) are compressed to WebP format using `flutter_image_compress` before upload to save storage.
- **Notifications:** Integrated with `firebase_messaging` to ensure alerts arrive even if the app is closed.

---

## 5. Safety & Community Integrity
- **Scam Prevention:** The AI scans for keywords related to "deposit fees" or "referral commissions" to block fraudulent posts.
- **Rating System:** A post-session rating system ensures that only high-quality tutors remain in the matching pool.
- **Reporting Mechanism:** Students can report tutors for "Information Mismatch" directly via the app.

---

## 6. Maintenance & Scalability (The "$0" Strategy)
- **Database:** PostgreSQL (Supabase) – 500MB is sufficient for ~50,000 text-based matching records.
- **Images:** 1GB Storage (Supabase) – With WebP compression (200KB/image), this fits ~5,000 verified profiles.
- **Serverless Hosting:** Vercel (Web) & GitHub Actions (Automation) maintain the system without dedicated server costs.
- **Maintenance:** A GitHub Action "Cron Job" pings the Supabase API once every 24 hours to prevent the free-tier database from going into sleep mode.

---

## 7. Roadmap to Launch
1.  **V1.0:** Database schema + RLS policies + Basic Flutter Auth.
2.  **V1.1:** Implementation of the SQL matching logic in Edge Functions.
3.  **V1.2:** AI Moderation and Semantic Matching integration.
4.  **V1.3:** Push Notification system (Firebase) setup.
5.  **V2.0:** Beta release to a small community for feedback.