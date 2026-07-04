import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/calorie_calculator.dart';
import '../../core/utils/validators.dart';
import '../../models/user_model.dart';
import '../../providers/progress_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/weight_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _gender = 'male';
  String _goal = 'weight_loss';
  String _activity = 'moderate';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final user = UserModel()
        ..id = const Uuid().v4()
        ..name = _nameController.text.trim()
        ..age = int.parse(_ageController.text.trim())
        ..weightKg = double.parse(_weightController.text.trim())
        ..heightCm = double.parse(_heightController.text.trim())
        ..gender = _gender
        ..goal = _goal
        ..activityLevel = _activity
        ..dailyStepGoal = 8000
        ..onboardingComplete = true
        ..createdAt = DateTime.now();

      user.dailyCalorieTarget = CalorieCalculator.calculateTdee(
        weightKg: user.weightKg,
        heightCm: user.heightCm,
        age: user.age,
        gender: user.gender,
        activityLevel: user.activityLevel,
        goal: user.goal,
      );

      await context.read<UserProvider>().saveUser(user);
      await context.read<WeightProvider>().addWeightLog(user.weightKg, note: 'Initial weight');
      await context.read<ProgressProvider>().loadProgress();
      await context.read<ProgressProvider>().recordActivity();

      if (!mounted) return;
      context.go('/home/dashboard');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Setup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => Validators.requiredText(value, 'Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                  validator: Validators.age,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'male', label: Text('Male')),
                    ButtonSegment(value: 'female', label: Text('Female')),
                    ButtonSegment(value: 'other', label: Text('Other')),
                  ],
                  selected: {_gender},
                  onSelectionChanged: (value) => setState(() => _gender = value.first),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Current Weight (kg)'),
                  validator: Validators.weight,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Height (cm)'),
                  validator: Validators.height,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _activity,
                  decoration: const InputDecoration(labelText: 'Activity Level'),
                  items: const [
                    DropdownMenuItem(value: 'sedentary', child: Text('Sedentary')),
                    DropdownMenuItem(value: 'light', child: Text('Lightly Active')),
                    DropdownMenuItem(value: 'moderate', child: Text('Moderately Active')),
                    DropdownMenuItem(value: 'active', child: Text('Active')),
                    DropdownMenuItem(value: 'very_active', child: Text('Very Active')),
                  ],
                  onChanged: (value) => setState(() => _activity = value ?? 'moderate'),
                ),
                const SizedBox(height: 20),
                const Text('Goal', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: AppConstants.goals.map((goal) {
                    final selected = _goal == goal;
                    final text = AppConstants.goalDisplayNames[goal] ?? goal;
                    final icon = switch (goal) {
                      'weight_loss' => '🔥',
                      'muscle_gain' => '💪',
                      _ => '⚖️',
                    };
                    return SizedBox(
                      width: 170,
                      child: GlassCard(
                        borderColor: selected ? Colors.cyanAccent : null,
                        onTap: () => setState(() => _goal = goal),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(icon, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 8),
                            Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: NeonButton(
                    label: 'Start Journey',
                    isLoading: _isSaving,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
