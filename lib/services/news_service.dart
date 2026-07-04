import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';

class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'Device is offline';
}

class NewsService {
  static const String _baseUrl = 'https://newsapi.org/v2/everything';

  Future<List<Map<String, dynamic>>> fetchFitnessNews() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final isOffline = connectivity is List<ConnectivityResult>
          ? connectivity.contains(ConnectivityResult.none)
          : connectivity == ConnectivityResult.none;

      if (isOffline) {
        throw const OfflineException();
      }

      if (AppConstants.newsApiKey.trim().isEmpty) {
        return getOfflineFallbackArticles();
      }

      final uri = Uri.parse(_baseUrl).replace(queryParameters: {
        'q': 'fitness diet nutrition workout',
        'sortBy': 'publishedAt',
        'language': 'en',
        'pageSize': '20',
        'apiKey': AppConstants.newsApiKey,
      });

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final articles = (data['articles'] as List<dynamic>? ?? const []);

      return articles.map((article) {
        final map = article as Map<String, dynamic>;
        final source = map['source'] as Map<String, dynamic>?;

        return {
          'title': (map['title'] ?? 'Untitled').toString(),
          'description': (map['description'] ?? 'No description').toString(),
          'url': (map['url'] ?? '').toString(),
          'urlToImage': (map['urlToImage'] ?? '').toString(),
          'publishedAt': (map['publishedAt'] ?? DateTime.now().toIso8601String()).toString(),
          'source': (source?['name'] ?? 'Unknown').toString(),
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> getOfflineFallbackArticles() {
    final now = DateTime.now().toIso8601String();
    return [
      {
        'title': 'Strength Training Basics for Busy Professionals',
        'description': 'A practical plan to build strength in 30 minutes per day with progressive overload.',
        'url': 'https://example.com/fitness-strength-basics',
        'urlToImage': '',
        'publishedAt': now,
        'source': 'FitVerse Offline',
      },
      {
        'title': 'Meal Prep Framework for Sustainable Fat Loss',
        'description': 'Use a simple plate model to control calories while maintaining satiety and micronutrients.',
        'url': 'https://example.com/meal-prep-fat-loss',
        'urlToImage': '',
        'publishedAt': now,
        'source': 'FitVerse Offline',
      },
      {
        'title': 'How Many Steps Do You Actually Need?',
        'description': 'Movement consistency matters more than perfection. Learn to progress from 5k to 10k steps.',
        'url': 'https://example.com/steps-guide',
        'urlToImage': '',
        'publishedAt': now,
        'source': 'FitVerse Offline',
      },
      {
        'title': 'Protein Distribution Across the Day',
        'description': 'Distributing protein into 3-4 meals can improve recovery and daily adherence.',
        'url': 'https://example.com/protein-distribution',
        'urlToImage': '',
        'publishedAt': now,
        'source': 'FitVerse Offline',
      },
      {
        'title': 'Sleep and Recovery: The Hidden Performance Multiplier',
        'description': 'Improve workout output by optimizing sleep routines, light exposure, and stress management.',
        'url': 'https://example.com/sleep-recovery',
        'urlToImage': '',
        'publishedAt': now,
        'source': 'FitVerse Offline',
      },
    ];
  }
}
