import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotifyapp/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _dobController;
  late TextEditingController _emergencyPhoneController;
  late TextEditingController _medicalNotesController;

  late DateTime _selectedDob;
  late String _selectedGender;
  String? _selectedSwimmingLevel;
  bool _isSaving = false;
  bool _initialized = false;

  static const List<String> _swimmingLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Competitive',
  ];

  static const List<String> _genders = ['Male', 'Female'];

  @override
  void initState() {
    super.initState();
    final swimmer = context.read<AuthenticationBloc>().state.user?.swimmer;
    if (swimmer != null) {
      _nameController = TextEditingController(text: swimmer.fullName);
      _selectedDob = swimmer.dateOfBirth;
      _dobController = TextEditingController(
        text: _formatDate(swimmer.dateOfBirth),
      );
      _selectedGender =
          _genders.contains(swimmer.gender) ? swimmer.gender : 'not specified';
      _selectedSwimmingLevel =
          _swimmingLevels.contains(swimmer.swimmingLevel)
              ? swimmer.swimmingLevel
              : null;
      _emergencyPhoneController = TextEditingController(
        text: swimmer.emergencyContactPhone ?? '',
      );
      _medicalNotesController = TextEditingController(
        text: swimmer.medicalNotes ?? '',
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    if (_initialized) {
      _nameController.dispose();
      _dobController.dispose();
      _emergencyPhoneController.dispose();
      _medicalNotesController.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob,
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _selectedDob = DateTime.utc(picked.year, picked.month, picked.day);
        _dobController.text = _formatDate(_selectedDob);
      });
    }
  }

  Future<void> _saveProfile(Swimmer currentSwimmer) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final emergencyPhone = _emergencyPhoneController.text.trim();
      final medicalNotes = _medicalNotesController.text.trim();

      final updated = currentSwimmer.copyWith(
        fullName: _nameController.text.trim(),
        dateOfBirth: _selectedDob,
        gender: _selectedGender,
        swimmingLevel: _selectedSwimmingLevel,
        emergencyContactPhone: emergencyPhone.isEmpty ? null : emergencyPhone,
        medicalNotes: medicalNotes.isEmpty ? null : medicalNotes,
      );

      await context
          .read<AuthenticationBloc>()
          .userRepository
          .updateSwimmerData(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully.'),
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
          content: const Text('Could not save profile. Please try again.'),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.78),
        fontSize: 14,
      ),
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.45),
        fontSize: 14,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF48CAE4), size: 20),
      suffixIcon: suffixIcon,
      fillColor: Colors.white.withValues(alpha: 0.1),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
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
          width: 1.2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final swimmer = context.watch<AuthenticationBloc>().state.user?.swimmer;

    if (swimmer == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0C4A8A),
              Color(0xFF062C5B),
              Color(0xFF031936),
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
                        'Swimmer Profile',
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFF00B4D8)
                                    .withValues(alpha: 0.25),
                                child: Text(
                                  swimmer.fullName.isNotEmpty
                                      ? swimmer.fullName[0].toUpperCase()
                                      : 'S',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      swimmer.fullName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      swimmer.email,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.72),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        Text(
                          'Required Details',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(color: Colors.white),
                          validator: (val) {
                            if (val == null || val.trim().length < 2) {
                              return 'Please enter your full name';
                            }
                            return null;
                          },
                          decoration: _fieldDecoration(
                            label: 'Full Name',
                            icon: CupertinoIcons.person_fill,
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _dobController,
                          readOnly: true,
                          onTap: _pickDateOfBirth,
                          style: const TextStyle(color: Colors.white),
                          decoration: _fieldDecoration(
                            label: 'Date of Birth',
                            icon: CupertinoIcons.calendar,
                            suffixIcon: Icon(
                              Icons.edit_calendar_rounded,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          initialValue: _selectedGender,
                          dropdownColor: const Color(0xFF072F5E),
                          style: const TextStyle(color: Colors.white),
                          iconEnabledColor:
                              Colors.white.withValues(alpha: 0.75),
                          decoration: _fieldDecoration(
                            label: 'Gender',
                            icon: CupertinoIcons.person_2_fill,
                          ),
                          items: _genders
                              .map(
                                (g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(g),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedGender = val);
                            }
                          },
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Optional Safety Details',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Help lifeguards respond faster in an emergency.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _emergencyPhoneController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: Colors.white),
                          decoration: _fieldDecoration(
                            label: 'Emergency Contact Phone',
                            hint: 'e.g. +20 100 000 0000',
                            icon: CupertinoIcons.phone_fill,
                          ),
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          initialValue: _selectedSwimmingLevel,
                          dropdownColor: const Color(0xFF072F5E),
                          style: const TextStyle(color: Colors.white),
                          iconEnabledColor:
                              Colors.white.withValues(alpha: 0.75),
                          decoration: _fieldDecoration(
                            label: 'Swimming Level',
                            hint: 'Select your swimming level',
                            icon: Icons.pool_rounded,
                          ),
                          items: _swimmingLevels
                              .map(
                                (level) => DropdownMenuItem(
                                  value: level,
                                  child: Text(level),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => _selectedSwimmingLevel = val);
                          },
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _medicalNotesController,
                          maxLines: 3,
                          style: const TextStyle(color: Colors.white),
                          decoration: _fieldDecoration(
                            label: 'Medical Notes',
                            hint: 'Allergies, asthma, heart conditions, etc.',
                            icon: Icons.medical_information_outlined,
                          ),
                        ),
                        const SizedBox(height: 26),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed:
                                _isSaving ? null : () => _saveProfile(swimmer),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0A3D7A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Color(0xFF0A3D7A),
                                    ),
                                  )
                                : const Text(
                                    'Save Changes',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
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
