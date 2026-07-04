import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../providers/calorie_provider.dart';
import '../../widgets/neon_button.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({super.key});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _gramsController = TextEditingController(text: '100');
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController(text: '0');
  final _carbsController = TextEditingController(text: '0');
  final _fatController = TextEditingController(text: '0');

  String _mealType = 'snack';

  @override
  void dispose() {
    _nameController.dispose();
    _gramsController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await context.read<CalorieProvider>().addCustomLog(
          name: _nameController.text.trim(),
          mealType: _mealType,
          servingGrams: double.parse(_gramsController.text.trim()),
          calories: double.parse(_caloriesController.text.trim()),
          protein: double.parse(_proteinController.text.trim()),
          carbs: double.parse(_carbsController.text.trim()),
          fat: double.parse(_fatController.text.trim()),
        );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Food Entry')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Food Name'),
                  validator: (value) => Validators.requiredText(value, 'Food Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _gramsController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Serving Size (g)'),
                  validator: (value) => Validators.positiveNumber(value, 'Serving Size'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _caloriesController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Calories'),
                  validator: (value) => Validators.positiveNumber(value, 'Calories'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _proteinController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Protein (g)'),
                  validator: (value) => Validators.positiveNumber(value, 'Protein'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _carbsController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Carbs (g)'),
                  validator: (value) => Validators.positiveNumber(value, 'Carbs'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fatController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Fat (g)'),
                  validator: (value) => Validators.positiveNumber(value, 'Fat'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _mealType,
                  items: const [
                    DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
                    DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
                    DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
                    DropdownMenuItem(value: 'snack', child: Text('Snack')),
                  ],
                  onChanged: (value) => setState(() => _mealType = value ?? 'snack'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: NeonButton(label: 'Add Food Entry', onPressed: _submit),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
