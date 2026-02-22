import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../data/tutor_profile_service.dart';
import '../../domain/models/tutor_metadata_model.dart';

class TutorProfilePage extends StatefulWidget {
  const TutorProfilePage({super.key});

  @override
  State<TutorProfilePage> createState() => _TutorProfilePageState();
}

class _TutorProfilePageState extends State<TutorProfilePage> {
  final _service = TutorProfileService();
  final _bioCtrl = TextEditingController();
  TutorMetadataModel? _profile;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await _service.fetchMyProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _bioCtrl.text = profile?.bio ?? '';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_profile == null) return;
    setState(() => _saving = true);
    try {
      await _service.upsertProfile(_profile!.copyWith(bio: _bioCtrl.text.trim()));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? _EmptyProfile(onSetup: _loadProfile)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Verification badge ──────────────
                      _VerificationBanner(isVerified: _profile!.isVerified),
                      const SizedBox(height: 20),

                      // ── Subjects ────────────────────────
                      _InfoCard(
                        label: 'Subjects',
                        value: _profile!.subjects.isEmpty
                            ? 'Not set'
                            : _profile!.subjects.join(', '),
                        icon: Icons.book_outlined,
                      ),
                      const SizedBox(height: 12),

                      // ── Grades ──────────────────────────
                      _InfoCard(
                        label: 'Grade Levels',
                        value: _profile!.grades.isEmpty
                            ? 'Not set'
                            : _profile!.grades.join(', '),
                        icon: Icons.grade_outlined,
                      ),
                      const SizedBox(height: 12),

                      // ── Rating ──────────────────────────
                      _InfoCard(
                        label: 'Rating',
                        value: _profile!.rating != null
                            ? '${_profile!.rating!.toStringAsFixed(1)} / 5.0'
                            : 'Not yet rated',
                        icon: Icons.star_outline,
                      ),
                      const SizedBox(height: 20),

                      // ── Bio ─────────────────────────────
                      Text('Bio',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _bioCtrl,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText: 'Tell students about your experience...',
                        ),
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  final bool isVerified;
  const _VerificationBanner({required this.isVerified});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isVerified
            ? Colors.green.shade50
            : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isVerified ? Colors.green.shade300 : Colors.orange.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isVerified ? Icons.verified_user : Icons.pending_outlined,
            color: isVerified ? Colors.green[700] : Colors.orange[700],
          ),
          const SizedBox(width: 10),
          Text(
            isVerified ? 'Verified Tutor' : 'Verification Pending',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isVerified ? Colors.green[700] : Colors.orange[700],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _InfoCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      tileColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

class _EmptyProfile extends StatelessWidget {
  final VoidCallback onSetup;
  const _EmptyProfile({required this.onSetup});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No profile found.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: onSetup, child: const Text('Set up profile')),
        ],
      ),
    );
  }
}
