'use server';

import { revalidatePath } from 'next/cache';
import { createSupabaseServerClient } from '@/lib/supabase';
import { tutorRequestSchema, type TutorRequestInput } from '@/lib/validations';

export type ActionResult =
  | { success: true; requestId: string }
  | { success: false; error: string };

/**
 * Server Action: validates and inserts a new learning_request row.
 *
 * Uses Supabase Anonymous Auth so the submission is traceable for
 * abuse prevention but the student's real identity is not collected.
 * If the session already exists (returning anonymous user), it reuses it.
 */
export async function submitTutorRequest(
  data: TutorRequestInput,
): Promise<ActionResult> {
  // ── Validate ───────────────────────────────────────────────
  const parsed = tutorRequestSchema.safeParse(data);
  if (!parsed.success) {
    const firstError = parsed.error.errors[0]?.message ?? 'Validation failed.';
    return { success: false, error: firstError };
  }

  const { subject, grade, district, ward, mode, budget, requirements } =
    parsed.data;

  try {
    const supabase = await createSupabaseServerClient();

    // ── Anonymous Auth ─────────────────────────────────────
    // Sign in anonymously so we have a student_id for RLS.
    // This does NOT require the user to register an account.
    const {
      data: { user },
      error: authError,
    } = await supabase.auth.signInAnonymously();

    if (authError || !user) {
      console.error('[submitTutorRequest] Auth error:', authError);
      return { success: false, error: 'Authentication failed. Please try again.' };
    }

    // ── Ensure profile row exists ──────────────────────────
    // The handle_new_user trigger creates a 'student' profile on
    // first anonymous sign-in. On repeated visits the upsert is
    // a no-op due to the ON CONFLICT DO NOTHING clause.
    await supabase.from('profiles').upsert(
      { id: user.id, role: 'student' },
      { onConflict: 'id', ignoreDuplicates: true },
    );

    // ── Insert learning_request ────────────────────────────
    const { data: inserted, error: insertError } = await supabase
      .from('learning_requests')
      .insert({
        student_id: user.id,
        subject,
        grade,
        requirements,
        location_json: { district, ward: ward ?? null, mode_preference: mode },
        budget: budget ?? null,
        status: 'open',
      })
      .select('id')
      .single();

    if (insertError) {
      console.error('[submitTutorRequest] Insert error:', insertError);
      return { success: false, error: 'Failed to submit request. Please try again.' };
    }

    revalidatePath('/request');
    return { success: true, requestId: inserted.id };
  } catch (err) {
    console.error('[submitTutorRequest] Unexpected error:', err);
    return { success: false, error: 'An unexpected error occurred.' };
  }
}
