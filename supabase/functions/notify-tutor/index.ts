// ============================================================
// Supabase Edge Function: notify-tutor
// Triggered by a Database Webhook on INSERT into matches.
// Fetches the tutor's FCM token and sends a push notification
// via the Firebase Cloud Messaging HTTP v1 API.
// ============================================================
import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

interface MatchRecord {
  id: string;
  request_id: string;
  tutor_id: string;
  status: string;
  ai_reason: string | null;
}

interface WebhookPayload {
  type: "INSERT" | "UPDATE" | "DELETE";
  table: string;
  record: MatchRecord;
}

serve(async (req: Request) => {
  try {
    if (req.method !== "POST") {
      return json({ error: "Method not allowed" }, 405);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      { auth: { autoRefreshToken: false, persistSession: false } },
    );

    const payload: WebhookPayload = await req.json();

    // Only fire on new 'pending' match insertions
    if (payload.type !== "INSERT" || payload.table !== "matches") {
      return json({ skipped: true }, 200);
    }

    const match = payload.record;
    if (!match?.tutor_id || match.status !== "pending") {
      return json({ skipped: true, reason: "Not a pending invitation." }, 200);
    }

    // ── Fetch tutor's FCM token ───────────────────────────────
    const { data: tutorMeta, error: metaError } = await supabase
      .from("tutor_metadata")
      .select("fcm_token")
      .eq("id", match.tutor_id)
      .single();

    if (metaError || !tutorMeta?.fcm_token) {
      console.warn(`[notify-tutor] No FCM token for tutor ${match.tutor_id}`);
      return json({ message: "No FCM token — notification skipped." }, 200);
    }

    // ── Fetch request details for notification body ───────────
    const { data: request } = await supabase
      .from("learning_requests")
      .select("subject, grade, location_json")
      .eq("id", match.request_id)
      .single();

    const subject = request?.subject ?? "a subject";
    const district =
      (request?.location_json as Record<string, string> | null)?.district ??
      "your area";

    // ── Build FCM HTTP v1 payload ─────────────────────────────
    const fcmProjectId = Deno.env.get("FCM_PROJECT_ID")!;
    const serviceAccountJson = Deno.env.get("FCM_SERVICE_ACCOUNT_KEY")!;
    const accessToken = await getFcmAccessToken(serviceAccountJson);

    const fcmBody = {
      message: {
        token: tutorMeta.fcm_token,
        notification: {
          title: "🎓 New Match Invitation!",
          body: `A student needs a ${subject} tutor in ${district}. Tap to view.`,
        },
        data: {
          match_id: match.id,
          request_id: match.request_id,
          type: "MATCH_INVITATION",
        },
        android: {
          priority: "high",
          notification: {
            channel_id: "match_invitations",
            click_action: "FLUTTER_NOTIFICATION_CLICK",
          },
        },
        apns: {
          headers: { "apns-priority": "10" },
          payload: {
            aps: {
              sound: "default",
              badge: 1,
              "content-available": 1,
            },
          },
        },
      },
    };

    const fcmRes = await fetch(
      `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${accessToken}`,
        },
        body: JSON.stringify(fcmBody),
      },
    );

    if (!fcmRes.ok) {
      const errText = await fcmRes.text();
      throw new Error(`FCM error ${fcmRes.status}: ${errText}`);
    }

    const fcmData = await fcmRes.json();
    console.log(`[notify-tutor] Notification sent to tutor ${match.tutor_id}. FCM name: ${fcmData.name}`);

    return json({
      message: "Push notification sent.",
      tutor_id: match.tutor_id,
      fcm_message_name: fcmData.name,
    }, 200);
  } catch (err) {
    console.error("[notify-tutor] Error:", err);
    return json({ error: (err as Error).message }, 500);
  }
});

// ── FCM OAuth2 Helper ─────────────────────────────────────────
/**
 * Creates a short-lived Google OAuth2 access token from a Firebase
 * service account JSON key, using a manually-assembled JWT.
 * No external JWT libraries needed (uses Deno's built-in crypto.subtle).
 */
async function getFcmAccessToken(serviceAccountJson: string): Promise<string> {
  const sa = JSON.parse(serviceAccountJson);
  const now = Math.floor(Date.now() / 1000);

  const headerB64 = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claimsB64 = b64url(
    JSON.stringify({
      iss: sa.client_email,
      sub: sa.client_email,
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
    }),
  );

  const signingInput = `${headerB64}.${claimsB64}`;

  // Import RSA-PKCS1v1.5 private key
  const pemBody = (sa.private_key as string)
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\s/g, "");

  const keyBytes = Uint8Array.from(atob(pemBody), (c) => c.charCodeAt(0));
  const cryptoKey = await crypto.subtle.importKey(
    "pkcs8",
    keyBytes,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );

  const sigBuffer = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    cryptoKey,
    new TextEncoder().encode(signingInput),
  );

  const sigB64 = btoa(String.fromCharCode(...new Uint8Array(sigBuffer)))
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=/g, "");

  const jwt = `${signingInput}.${sigB64}`;

  // Exchange JWT for an access token
  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  if (!tokenRes.ok) {
    const e = await tokenRes.text();
    throw new Error(`Failed to get FCM access token: ${e}`);
  }

  const tokenData = await tokenRes.json();
  return tokenData.access_token as string;
}

function b64url(input: string): string {
  return btoa(input)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=/g, "");
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
