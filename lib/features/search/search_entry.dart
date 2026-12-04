import 'package:flutter/material.dart';

class SearchEntry {
  const SearchEntry(
    this.title,
    this.route,
    this.icon, {
    this.category = 'Page',
    this.keywords = const [],
  });

  final String title;
  final String route;
  final IconData icon;
  final String category;
  final List<String> keywords;

  bool matches(String q) => scoreFor(q) > 0;

  int scoreFor(String q) {
    if (q.isEmpty) return 0;
    var score = 0;
    final titleLower = title.toLowerCase();
    if (titleLower == q) score += 100;
    if (titleLower.startsWith(q)) score += 60;
    if (titleLower.contains(q)) score += 40;
    if (category.toLowerCase().contains(q)) score += 20;
    for (final kw in keywords) {
      if (kw.toLowerCase().contains(q)) score += 25;
    }
    if (route.toLowerCase().contains(q.replaceAll(' ', '-'))) score += 15;
    return score;
  }
}