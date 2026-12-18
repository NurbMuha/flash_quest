import 'package:flutter/material.dart';

/// Title, icon and color for each deck category from the Trivia API.
class CategoryStyle {
  const CategoryStyle({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  /// Returns the style for a category id like "science".
  /// Unknown ids get a neutral default so the app never crashes.
  static CategoryStyle of(String categoryId) {
    return _styles[categoryId] ??
        CategoryStyle(
          title: _prettify(categoryId),
          icon: Icons.style,
          color: Colors.indigo,
        );
  }

  /// "sport_and_leisure" -> "Sport And Leisure"
  static String _prettify(String id) {
    return id
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}

const Map<String, CategoryStyle> _styles = {
  'arts_and_literature': CategoryStyle(
    title: 'Arts & Literature',
    icon: Icons.palette,
    color: Colors.pink,
  ),
  'film_and_tv': CategoryStyle(
    title: 'Film & TV',
    icon: Icons.movie,
    color: Colors.deepPurple,
  ),
  'food_and_drink': CategoryStyle(
    title: 'Food & Drink',
    icon: Icons.restaurant,
    color: Colors.orange,
  ),
  'general_knowledge': CategoryStyle(
    title: 'General Knowledge',
    icon: Icons.lightbulb,
    color: Colors.amber,
  ),
  'geography': CategoryStyle(
    title: 'Geography',
    icon: Icons.public,
    color: Colors.teal,
  ),
  'history': CategoryStyle(
    title: 'History',
    icon: Icons.account_balance,
    color: Colors.brown,
  ),
  'music': CategoryStyle(
    title: 'Music',
    icon: Icons.music_note,
    color: Colors.purple,
  ),
  'science': CategoryStyle(
    title: 'Science',
    icon: Icons.science,
    color: Colors.blue,
  ),
  'society_and_culture': CategoryStyle(
    title: 'Society & Culture',
    icon: Icons.groups,
    color: Colors.cyan,
  ),
  'sport_and_leisure': CategoryStyle(
    title: 'Sport & Leisure',
    icon: Icons.sports_soccer,
    color: Colors.green,
  ),
};
