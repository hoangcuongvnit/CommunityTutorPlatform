import 'package:supabase_flutter/supabase_flutter.dart';

/// Singleton wrapper around the Supabase client.
///
/// Call [SupabaseService.initialize] once in [main] before any usage.
/// All data-access classes reference [SupabaseService.client] directly.
class SupabaseService {
  SupabaseService._();

  static SupabaseService? _instance;

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  // ── Initialisation ───────────────────────────────────────────

  /// Must be called once at app startup (before [runApp]).
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
      storageOptions: const StorageClientOptions(
        retryAttempts: 3,
      ),
    );
  }

  // ── Accessors ────────────────────────────────────────────────

  /// The underlying [SupabaseClient]. Use this for all DB / storage calls.
  static SupabaseClient get client => Supabase.instance.client;

  /// The currently authenticated [User], or `null` when signed out.
  static User? get currentUser => client.auth.currentUser;

  /// UUID of the currently authenticated user, or `null`.
  static String? get currentUserId => currentUser?.id;

  /// Stream of [AuthState] changes — useful for BLoC event sources.
  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;
}
