// ============================================================
// Supabase Edge Function: match-engine
// Triggered by a Database Webhook on INSERT into learning_requests.
// Performs a two-tier (SQL hard-filter + AI soft-filter) match
// and inserts top-3 tutor invitations into the matches table.
// ============================================================
import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// ── Types ────────────────────────────────────────────────────
interface LearningRequest {
  id: string;
  student_id: string;
  subject: string;
  grade: string;
  requirements: string | null;
  location_json: Record<string, unknown> | null;
  budget: number | null;
}

interface TutorCandidate {
  id: string;
  bio: string | null;
  subjects: string[];
  grades: string[];
  location_json: Record<string, unknown> | null;
  rating: number | null;
  schedule_json: unknown[] | null;
}

interface AIMatchResult {
  id: string;
  reason: string;
}

interface WebhookPayload {
  type: "INSERT" | "UPDATE" | "DELETE";
  table: string;
  record: LearningRequest;
  schema: string;
}

// ── Handler ───────────────────────────────────────────────────
serve(async (req: Request) => {
  try {
    if (req.method !== "POST") {
      return json({ error: "Method not allowed" }, 405);
    }

    // ── Admin client — bypasses RLS (service_role) ────────────
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      { auth: { autoRefreshToken: false, persistSession: false } },
    );

    const payload: WebhookPayload = await req.json();

    // Only react to INSERT events on learning_requests
    if (payload.type !== "INSERT" || payload.table !== "learning_requests") {
      return json({ skipped: true }, 200);
    }

    const request: LearningRequest = payload.record;
    if (!request?.id || !request.subject || !request.grade) {
      return json({ error: "Invalid or incomplete learning_request record." }, 400);
    }

    console.log(`[match-engine] Processing request ${request.id}`);

    // ══════════════════════════════════════════════════════════
    // LEVEL 1 — HARD FILTER (SQL)
    // Find verified tutors matching subject, grade, and location.
    // ══════════════════════════════════════════════════════════
    const { data: candidates, error: candidateError } = await supabase
      .from("tutor_metadata")
      .select("id, bio, subjects, grades, location_json, rating, schedule_json")
      .contains("subjects", [request.subject])
      .contains("grades", [request.grade])
      .eq("is_verified", true)
      .not("rating", "is", null)
      .gte("rating", 3.5)
      .order("rating", { ascending: false })
      .limit(20); // Fetch more, then location-narrow in memory

    if (candidateError) throw candidateError;

    let filtered: TutorCandidate[] = candidates ?? [];

    // Narrow by district if the request specifies one
    const requestDistrict =
      (request.location_json as Record<string, string> | null)?.district ?? null;

    if (requestDistrict && filtered.length > 0) {
      const districtMatches = filtered.filter((t) => {
        const loc = t.location_json as Record<string, unknown> | null;
        if (!loc) return false;
        const d = loc.district;
        return Array.isArray(d) ? d.includes(requestDistrict) : d === requestDistrict;
      });
      // Keep district-matched tutors; fall back to all if none found
      if (districtMatches.length > 0) filtered = districtMatches;
    }

    // Take top-10 for AI
    filtered = filtered.slice(0, 10);

    if (filtered.length === 0) {
      console.warn(`[match-engine] No hard-matched tutors for request ${request.id}`);
      return json({ message: "No matching tutors found.", invited: [] }, 200);
    }

    // Mark request as "matching"
    await supabase
      .from("learning_requests")
      .update({ status: "matching" })
      .eq("id", request.id);

    // ══════════════════════════════════════════════════════════
    // LEVEL 2 — SOFT FILTER (AI — gpt-4o-mini)
    // ══════════════════════════════════════════════════════════
    const openaiKey = Deno.env.get("OPENAI_API_KEY");
    if (!openaiKey) throw new Error("OPENAI_API_KEY environment variable is not set.");

    const tutorSummaries = filtered.map((t) => ({
      id: t.id,
      bio: t.bio ?? "No bio provided.",
      rating: t.rating ?? "N/A",
    }));

    const systemPrompt = `You are an expert educational consultant specialising in tutor-student matching.
Analyse each tutor's bio against the student's specific requirements and select the 3 best fits.
You MUST respond with ONLY a valid JSON object with a single key "matches" whose value is an array of exactly 3 objects.
Each object has exactly two keys: "id" (string — the tutor UUID) and "reason" (string — max 25 words explaining the fit).
Do not include any markdown, code fences, or extra text.`;

    const userPrompt = `Student learning request:
- Subject: ${request.subject}
- Grade: ${request.grade}
- Requirements / Struggles: ${request.requirements ?? "Not specified."}
- Budget: ${request.budget ? `${request.budget} VND/hr` : "Not specified."}

Available tutor candidates (JSON):
${JSON.stringify(tutorSummaries, null, 2)}

Return the top 3 best-fit tutor IDs with a brief reason for each.`;

    const openaiRes = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${openaiKey}`,
      },
      body: JSON.stringify({
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userPrompt },
        ],
        temperature: 0.2,
        response_format: { type: "json_object" },
      }),
    });

    if (!openaiRes.ok) {
      const errBody = await openaiRes.text();
      throw new Error(`OpenAI API error ${openaiRes.status}: ${errBody}`);
    }

    const openaiData = await openaiRes.json();
    const rawContent: string = openaiData.choices[0].message.content;

    let aiMatches: AIMatchResult[] = [];
    try {
      const parsed = JSON.parse(rawContent);
      // Normalise various shapes the model might return
      const arr = parsed.matches ?? parsed.tutors ?? parsed.results ?? parsed;
      aiMatches = Array.isArray(arr) ? arr : [];
    } catch {
      throw new Error(`Failed to parse OpenAI JSON response: ${rawContent}`);
    }

    // Validate that returned IDs are in our candidate list (prevent hallucination)
    const validIds = new Set(filtered.map((t) => t.id));
    const safeMatches = aiMatches
      .filter((m) => m.id && validIds.has(m.id))
      .slice(0, 3);

    if (safeMatches.length === 0) {
      console.warn("[match-engine] AI returned no valid tutor IDs. Falling back to top-3 by rating.");
      safeMatches.push(
        ...filtered.slice(0, 3).map((t) => ({
          id: t.id,
          reason: "Selected by rating (AI fallback).",
        })),
      );
    }

    // ══════════════════════════════════════════════════════════
    // DATABASE UPDATE — INSERT match rows (service_role only)
    // ══════════════════════════════════════════════════════════
    const matchInserts = safeMatches.map((m) => ({
      request_id: request.id,
      tutor_id: m.id,
      status: "pending",
      ai_reason: m.reason,
    }));

    const { error: matchError } = await supabase
      .from("matches")
      .insert(matchInserts);

    if (matchError) throw matchError;

    // Mark request as "matched"
    await supabase
      .from("learning_requests")
      .update({ status: "matched" })
      .eq("id", request.id);

    const invitedIds = safeMatches.map((m) => m.id);
    console.log(`[match-engine] Request ${request.id} matched → tutors: ${invitedIds.join(", ")}`);

    return json({
      message: "Matching complete.",
      request_id: request.id,
      invited_tutor_ids: invitedIds,
    }, 200);
  } catch (err) {
    console.error("[match-engine] Unhandled error:", err);
    return json({ error: (err as Error).message }, 500);
  }
});

// ── Helpers ──────────────────────────────────────────────────
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
