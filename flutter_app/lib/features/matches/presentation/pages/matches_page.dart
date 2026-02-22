import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/match_stream_service.dart';
import '../../domain/models/match_model.dart';
import '../widgets/match_invitation_card.dart';

/// Main screen for tutors — shows real-time match invitations
/// via a [StreamBuilder] connected to the Supabase Realtime channel.
class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  final _service = MatchStreamService();

  // Track loading state per card to prevent double taps
  final _loadingIds = <String>{};

  Future<void> _accept(MatchModel match) async {
    if (_loadingIds.contains(match.id)) return;
    setState(() => _loadingIds.add(match.id));
    try {
      await _service.acceptInvitation(match.id);
    } catch (e) {
      _showError('Failed to accept: $e');
    } finally {
      if (mounted) setState(() => _loadingIds.remove(match.id));
    }
  }

  Future<void> _decline(MatchModel match) async {
    if (_loadingIds.contains(match.id)) return;
    setState(() => _loadingIds.add(match.id));
    try {
      await _service.declineInvitation(match.id);
    } catch (e) {
      _showError('Failed to decline: $e');
    } finally {
      if (mounted) setState(() => _loadingIds.remove(match.id));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Invitations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'My Profile',
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: StreamBuilder<List<MatchModel>>(
        stream: _service.watchMyInvitations(),
        builder: (context, snapshot) {
          // ── Loading ──────────────────────────────────
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ── Error ────────────────────────────────────
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Error: ${snapshot.error}',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final matches = snapshot.data ?? [];

          // ── Empty State ──────────────────────────────
          if (matches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 72, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No invitations yet.',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'ll be notified when a student is matched to you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          // ── Invitation List ──────────────────────────
          final pending =
              matches.where((m) => m.isPending).toList();
          final history =
              matches.where((m) => !m.isPending).toList();

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: CustomScrollView(
              slivers: [
                // Pending section
                if (pending.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        'Pending (${pending.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: Colors.orange[700]),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => MatchInvitationCard(
                        match: pending[i],
                        onAccept: () => _accept(pending[i]),
                        onDecline: () => _decline(pending[i]),
                      ),
                      childCount: pending.length,
                    ),
                  ),
                ],

                // History section
                if (history.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                      child: Text(
                        'History',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => MatchInvitationCard(
                        match: history[i],
                        onAccept: () {},
                        onDecline: () {},
                      ),
                      childCount: history.length,
                    ),
                  ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}
