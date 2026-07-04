import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/food_model.dart';
import '../../providers/calorie_provider.dart';
import '../../services/calorie_service.dart';
import '../../services/image_analyzer_service.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';

class ImageFoodScreen extends StatefulWidget {
  const ImageFoodScreen({super.key});

  @override
  State<ImageFoodScreen> createState() => _ImageFoodScreenState();
}

class _ImageFoodScreenState extends State<ImageFoodScreen> {
  final ImagePicker _picker = ImagePicker();
  final CalorieService _calorieService = CalorieService();
  final ImageAnalyzerService _analyzerService = ImageAnalyzerService();

  File? _image;
  FoodModel? _detectedFood;
  bool _analyzing = false;
  final TextEditingController _servingController = TextEditingController(text: '100');
  String _mealType = 'snack';

  @override
  void initState() {
    super.initState();
    _calorieService.loadFoods(context);
  }

  @override
  void dispose() {
    _servingController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final permission = source == ImageSource.camera
        ? await Permission.camera.request()
        : await Permission.photos.request();

    if (!permission.isGranted) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permission Needed'),
          content: const Text('Please grant permission to continue image analysis.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _detectedFood = null;
    });
  }

  Future<void> _analyze() async {
    if (_image == null) return;

    setState(() => _analyzing = true);
    final result = await _analyzerService.analyzeImage(_image!, _calorieService.allFoods);
    if (!mounted) return;
    setState(() {
      _detectedFood = result;
      _analyzing = false;
    });
  }

  Future<void> _confirmLog() async {
    final food = _detectedFood;
    if (food == null) return;

    final grams = double.tryParse(_servingController.text) ?? 100;
    await context.read<CalorieProvider>().addFoodLog(
          food: food,
          mealType: _mealType,
          grams: grams,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged ${food.name} successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Food Scan')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  child: _image == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Take Photo'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Choose from Gallery'),
                            ),
                          ],
                        )
                      : Image.file(_image!, fit: BoxFit.cover),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: NeonButton(label: 'Analyze Food', onPressed: _analyze),
                      ),
                      const SizedBox(height: 16),
                      if (_detectedFood != null) ...[
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'We detected: ${_detectedFood!.name} ${_detectedFood!.imageEmoji}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text('Calories: ${_detectedFood!.calories.toStringAsFixed(0)} /100g'),
                              Text('Protein: ${_detectedFood!.protein.toStringAsFixed(1)}g'),
                              Text('Carbs: ${_detectedFood!.carbs.toStringAsFixed(1)}g'),
                              Text('Fat: ${_detectedFood!.fat.toStringAsFixed(1)}g'),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _servingController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Serving size (g)'),
                              ),
                              const SizedBox(height: 8),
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
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _confirmLog,
                                  child: const Text('Confirm & Log'),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => context.push('/food-search'),
                                  child: const Text('Try Another Food'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_analyzing)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 120,
                          child: Lottie.asset(AppConstants.lottieAnalyzing),
                        ),
                        const SizedBox(height: 8),
                        const Text('Analyzing your food...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
