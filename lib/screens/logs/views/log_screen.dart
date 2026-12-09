import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotifyapp/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spotifyapp/models/user_log.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  String _selectedCategory = 'Water Condition';
  bool _isSubmitting = false;

  static const List<String> _categories = [
    'Water Condition',
    'Equipment',
    'Safety Note',
    'Other',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitLog({
    required String authorId,
    required String authorRole,
    required String authorName,
  }) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final docRef = FirebaseFirestore.instance.collection('logs').doc();
      final log = UserLog(
        logId: docRef.id,
        authorId: authorId,
        authorRole: authorRole,
        authorName: authorName,
        category: _selectedCategory,
        note: _noteController.text.trim(),
        createdAtUtc: DateTime.now().toUtc(),
      );
      await docRef.set(log.toDocument());
      _noteController.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Log saved.'),
          backgroundColor: const Color(0xFF0077B6),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not save log. Please try again.'),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _deleteLog(String logId) async {
    try {
      await FirebaseFirestore.instance.collection('logs').doc(logId).delete();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not delete log.'),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatTimestamp(DateTime utc) {
    final local = utc.toLocal();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$m/$d • $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthenticationBloc>().state.user;
    final isLifeguard = authUser?.isLifeguard ?? false;
    final authorId = isLifeguard
        ? (authUser?.lifeguard?.lifeguardId ?? '')
        : (authUser?.swimmer?.swimmerId ?? '');
    final authorName = isLifeguard
        ? (authUser?.lifeguard?.fullName ?? 'Lifeguard')
        : (authUser?.swimmer?.fullName ?? 'Swimmer');
    final authorRole = isLifeguard ? 'lifeguard' : 'swimmer';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A3D7A),
              Color(0xFF062854),
              Color(0xFF031733),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Logs & Notes',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // New Log Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Write a New Log',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isLifeguard
                                    ? 'Record patrol observations, equipment checks, or zone notes.'
                                    : 'Note anything unusual in the water, wristband feedback, or safety reminders.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _categories.map((cat) {
                                  final selected = _selectedCategory == cat;
                                  return ChoiceChip(
                                    label: Text(cat),
                                    selected: selected,
                                    onSelected: (_) {
                                      setState(() => _selectedCategory = cat);
                                    },
                                    selectedColor: const Color(0xFF00B4D8),
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.08),
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? const Color(0xFF031936)
                                          : Colors.white.withValues(alpha: 0.85),
                                      fontSize: 12.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                    side: BorderSide(
                                      color: selected
                                          ? const Color(0xFF00B4D8)
                                          : Colors.white.withValues(alpha: 0.2),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _noteController,
                                maxLines: 3,
                                style: const TextStyle(color: Colors.white),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please enter a note before saving';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: 'Write your observation or note...',
                                  hintStyle: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    fontSize: 14,
                                  ),
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.08),
                                  filled: true,
                                  contentPadding: const EdgeInsets.all(14),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.18),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF00B4D8),
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Colors.redAccent,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: _isSubmitting || authorId.isEmpty
                                      ? null
                                      : () => _submitLog(
                                            authorId: authorId,
                                            authorRole: authorRole,
                                            authorName: authorName,
                                          ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00B4D8),
                                    foregroundColor: const Color(0xFF031936),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: _isSubmitting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF031936),
                                          ),
                                        )
                                      : const Icon(Icons.note_add_outlined,
                                          size: 20),
                                  label: Text(
                                    _isSubmitting ? 'Saving...' : 'Save Log',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'Your Saved Logs',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (authorId.isEmpty)
                        Text(
                          'Sign in to view your logs.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        )
                      else
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('logs')
                              .where('AuthorId', isEqualTo: authorId)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF00B4D8),
                                  ),
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return Text(
                                'Could not load logs.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              );
                            }

                            final docs = snapshot.data?.docs ?? [];
                            final logs = docs
                                .map((d) => UserLog.fromDocument(d.id, d.data()))
                                .toList()
                              ..sort((a, b) =>
                                  b.createdAtUtc.compareTo(a.createdAtUtc));

                            if (logs.isEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.white.withValues(alpha: 0.05),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Text(
                                  'No logs yet. Write your first note above.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.65),
                                    fontSize: 13.5,
                                  ),
                                ),
                              );
                            }

                            return Column(
                              children: logs.map((log) {
                                return Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Colors.white.withValues(alpha: 0.07),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF00B4D8)
                                                  .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              log.category,
                                              style: const TextStyle(
                                                color: Color(0xFF48CAE4),
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            _formatTimestamp(log.createdAtUtc),
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.6),
                                              fontSize: 11.5,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          InkWell(
                                            onTap: () => _deleteLog(log.logId),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.white
                                                  .withValues(alpha: 0.55),
                                              size: 18,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        log.note,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
