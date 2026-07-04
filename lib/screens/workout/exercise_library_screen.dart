import 'package:flutter/material.dart';

import '../../models/workout_model.dart';
import '../../services/workout_service.dart';
import '../../widgets/exercise_card.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final WorkoutService _service = WorkoutService();
  final TextEditingController _searchController = TextEditingController();

  List<ExerciseModel> _all = [];
  List<ExerciseModel> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _service.loadWorkouts(context);
    final combined = [
      ..._service.getExercisesForLevel('beginner'),
      ..._service.getExercisesForLevel('intermediate'),
      ..._service.getExercisesForLevel('advanced'),
    ];

    setState(() {
      _all = combined;
      _filtered = combined;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    final q = value.toLowerCase();
    setState(() {
      _filtered = _all.where((e) {
        return e.name.toLowerCase().contains(q) || e.muscleGroup.toLowerCase().contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Library')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _search,
                    decoration: const InputDecoration(
                      hintText: 'Search exercise or muscle group',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: _filtered.isEmpty
                      ? const Center(child: Text('No exercises found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ExerciseCard(exercise: _filtered[index]),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
