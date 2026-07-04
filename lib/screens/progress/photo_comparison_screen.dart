import 'dart:io';

import 'package:flutter/material.dart';

class PhotoComparisonScreen extends StatefulWidget {
  const PhotoComparisonScreen({super.key, required this.photos});

  final List<String> photos;

  @override
  State<PhotoComparisonScreen> createState() => _PhotoComparisonScreenState();
}

class _PhotoComparisonScreenState extends State<PhotoComparisonScreen> {
  int _beforeIndex = 0;
  int _afterIndex = 1;
  double _divider = 0.5;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.length < 2) {
      return const Scaffold(
        body: Center(child: Text('Add at least 2 photos to compare.')),
      );
    }

    _afterIndex = _afterIndex >= photos.length ? photos.length - 1 : _afterIndex;

    return Scaffold(
      appBar: AppBar(title: const Text('Photo Comparison')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _beforeIndex,
                    decoration: const InputDecoration(labelText: 'Before'),
                    items: List.generate(
                      photos.length,
                      (index) => DropdownMenuItem(value: index, child: Text('Photo ${index + 1}')),
                    ),
                    onChanged: (value) => setState(() => _beforeIndex = value ?? 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _afterIndex,
                    decoration: const InputDecoration(labelText: 'After'),
                    items: List.generate(
                      photos.length,
                      (index) => DropdownMenuItem(value: index, child: Text('Photo ${index + 1}')),
                    ),
                    onChanged: (value) => setState(() => _afterIndex = value ?? 1),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: _divider,
              onChanged: (value) => setState(() => _divider = value),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final split = width * _divider;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Image.file(File(photos[_afterIndex]), fit: BoxFit.cover),
                    ),
                    ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: _divider,
                        child: Image.file(File(photos[_beforeIndex]), fit: BoxFit.cover, width: width),
                      ),
                    ),
                    Positioned(
                      left: split - 1,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 2, color: Colors.white),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(child: Text('Before')),
                const Expanded(child: Text('After', textAlign: TextAlign.right)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share comparison coming soon.')),
                  );
                },
                child: const Text('Share Comparison'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
