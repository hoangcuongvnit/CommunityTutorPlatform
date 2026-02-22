import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';

/// Handles all authentication flows.
/// Throws [AuthException] on failure — callers should catch and display errors.
class AuthRepository {
  final SupabaseClient _client = SupabaseService.client;

  // ── Sign Up ──────────────────────────────────────────────────

  /// Registers a new user.
  ///
  /// [role] must be `'tutor'` or `'student'`. It is stored in
  /// `raw_user_meta_data` so the `handle_new_user` DB trigger
  /// can set the correct enum value on the `profiles` row.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': role,
      },
    );
  }

  // ── Sign In ──────────────────────────────────────────────────

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ── Sign Out ─────────────────────────────────────────────────

  Future<void> signOut() => _client.auth.signOut();

  // ── Password Reset ───────────────────────────────────────────

  Future<void> resetPassword(String email) =>
      _client.auth.resetPasswordForEmail(email);

  // ── Auth State Stream ────────────────────────────────────────

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
