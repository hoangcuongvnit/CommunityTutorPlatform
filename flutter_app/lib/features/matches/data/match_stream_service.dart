import '../../../../core/services/supabase_service.dart';
import '../domain/models/match_model.dart';

/// Provides a real-time [Stream] of match invitations for the
/// currently authenticated tutor, and methods to accept / reject them.
class MatchStreamService {
  // ── Real-time Stream ─────────────────────────────────────────

  /// Emits the full list of [MatchModel] rows belonging to the
  /// current tutor whenever the `matches` table changes.
  ///
  /// The stream is filtered to `tutor_id = auth.uid()` server-side
  /// by the RLS policy, so this is safe to expose in the UI directly.
  Stream<List<MatchModel>> watchMyInvitations() {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return const Stream.empty();

    return SupabaseService.client
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('tutor_id', uid)
        .order('created_at', ascending: false)
        .map(
          (rows) => rows.map(MatchModel.fromJson).toList(),
        );
  }

  /// Convenience stream that returns only the pending invitations.
  Stream<List<MatchModel>> watchPendingInvitations() {
    return watchMyInvitations().map(
      (list) => list.where((m) => m.isPending).toList(),
    );
  }

  // ── Actions ──────────────────────────────────────────────────

  /// Sets the match status to `'accepted'`.
  /// RLS `matches__invited_tutor_update` policy enforces that the
  /// tutor can only accept rows they own and that are still 'pending'.
  Future<void> acceptInvitation(String matchId) async {
    await SupabaseService.client
        .from('matches')
        .update({'status': 'accepted'})
        .eq('id', matchId);
  }

  /// Sets the match status to `'rejected'`.
  Future<void> declineInvitation(String matchId) async {
    await SupabaseService.client
        .from('matches')
        .update({'status': 'rejected'})
        .eq('id', matchId);
  }
}
