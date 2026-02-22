import '../../../core/services/supabase_service.dart';
import '../domain/models/tutor_metadata_model.dart';

/// Handles all Supabase queries related to [tutor_metadata].
/// All operations respect RLS — only the authenticated tutor
/// can read or write their own row.
class TutorProfileService {
  // ── Fetch ────────────────────────────────────────────────────

  /// Returns the current tutor's metadata, or `null` if no row exists yet.
  Future<TutorMetadataModel?> fetchMyProfile() async {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return null;

    final data = await SupabaseService.client
        .from('tutor_metadata')
        .select()
        .eq('id', uid)
        .maybeSingle();

    return data == null ? null : TutorMetadataModel.fromJson(data);
  }

  // ── Upsert ───────────────────────────────────────────────────

  /// Creates or fully updates the tutor's metadata row.
  Future<void> upsertProfile(TutorMetadataModel model) async {
    await SupabaseService.client
        .from('tutor_metadata')
        .upsert(model.toJson(), onConflict: 'id');
  }

  // ── Patch ────────────────────────────────────────────────────

  /// Updates specific fields without touching the rest.
  Future<void> patchProfile(Map<String, dynamic> fields) async {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return;

    await SupabaseService.client
        .from('tutor_metadata')
        .update(fields)
        .eq('id', uid);
  }

  // ── FCM Token ────────────────────────────────────────────────

  /// Refreshes the tutor's FCM token so push notifications reach
  /// the current device. Called every time the app launches and
  /// FCM delivers a new token.
  Future<void> updateFcmToken(String token) async {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return;

    await SupabaseService.client
        .from('tutor_metadata')
        .update({'fcm_token': token})
        .eq('id', uid);
  }
}
