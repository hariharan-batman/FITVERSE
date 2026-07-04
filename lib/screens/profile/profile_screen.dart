import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/hive_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _gender = 'other';
  String _goal = 'maintenance';
  String _activity = 'moderate';
  double _stepGoal = 8000;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<UserProvider>().user;
    if (user != null && _nameController.text.isEmpty) {
      _nameController.text = user.name;
      _ageController.text = user.age.toString();
      _weightController.text = user.weightKg.toStringAsFixed(1);
      _heightController.text = user.heightCm.toStringAsFixed(0);
      _gender = user.gender;
      _goal = user.goal;
      _activity = user.activityLevel;
      _stepGoal = user.dailyStepGoal.toDouble();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('No profile found')));
    }

    final initials = user.name.trim().isNotEmpty
        ? user.name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'FV';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            GlassCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.neonBlue.withOpacity(0.2),
                    child: Text(initials),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Chip(label: Text(AppConstants.goalDisplayNames[user.goal] ?? user.goal)),
                        Text('Member since ${user.createdAt.year}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _metric('BMI', user.bmi.toStringAsFixed(1)),
                  _metric('Calories', '${user.dailyCalorieTarget}'),
                  _metric('Step Goal', '${user.dailyStepGoal}'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _section(
              title: 'Profile',
              child: Column(
                children: [
                  TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
                  const SizedBox(height: 8),
                  TextField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _gender,
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                      DropdownMenuItem(value: 'other', child: Text('Other')),
                    ],
                    onChanged: (value) => setState(() => _gender = value ?? 'other'),
                  ),
                ],
              ),
            ),
            _section(
              title: 'Body Metrics',
              child: Column(
                children: [
                  TextField(controller: _weightController, decoration: const InputDecoration(labelText: 'Weight (kg)')),
                  const SizedBox(height: 8),
                  TextField(controller: _heightController, decoration: const InputDecoration(labelText: 'Height (cm)')),
                ],
              ),
            ),
            _section(
              title: 'Goals',
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _goal,
                    items: AppConstants.goals
                        .map((g) => DropdownMenuItem(value: g, child: Text(AppConstants.goalDisplayNames[g] ?? g)))
                        .toList(),
                    onChanged: (value) => setState(() => _goal = value ?? 'maintenance'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _activity,
                    items: const [
                      DropdownMenuItem(value: 'sedentary', child: Text('Sedentary')),
                      DropdownMenuItem(value: 'light', child: Text('Lightly Active')),
                      DropdownMenuItem(value: 'moderate', child: Text('Moderately Active')),
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(value: 'very_active', child: Text('Very Active')),
                    ],
                    onChanged: (value) => setState(() => _activity = value ?? 'moderate'),
                  ),
                ],
              ),
            ),
            _section(
              title: 'Step Goal',
              child: Column(
                children: [
                  Slider(
                    min: 5000,
                    max: 20000,
                    divisions: 30,
                    value: _stepGoal,
                    label: _stepGoal.round().toString(),
                    onChanged: (value) => setState(() => _stepGoal = value),
                  ),
                  Text('${_stepGoal.round()} steps/day'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await context.read<UserProvider>().updateProfile(
                        name: _nameController.text.trim(),
                        age: int.tryParse(_ageController.text) ?? user.age,
                        gender: _gender,
                        weight: double.tryParse(_weightController.text) ?? user.weightKg,
                        height: double.tryParse(_heightController.text) ?? user.heightCm,
                        activityLevel: _activity,
                      );
                  await context.read<UserProvider>().updateGoal(_goal);
                  await context.read<UserProvider>().updateStepGoal(_stepGoal.round());
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated.')),
                  );
                },
                child: const Text('Save Changes'),
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Settings', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reset Weekly Workout Plan'),
                    onTap: () async {
                      final user = context.read<UserProvider>().user;
                      if (user == null) return;
                      final service = WorkoutService();
                      await service.loadWorkouts(context);
                      await context.read<WorkoutProvider>().generatePlan(user, service);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Workout plan regenerated.')),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Export Data'),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export feature coming soon.')),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reset App Data'),
                    onTap: () => _confirmReset(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('FitVerse v1.0.0+1'),
                  Text('Built with Flutter ðŸ’™'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text(title),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [child],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset App Data'),
        content: const Text('This will remove all local data. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );

    if (confirm != true) return;

    await HiveService.instance.clearAll();
    if (!context.mounted) return;
    context.go('/onboarding');
  }
}

