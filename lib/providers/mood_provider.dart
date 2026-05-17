
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_model.dart';

class MoodProvider extends ChangeNotifier {
  static const _storageKey = 'mood_entries';

  List<MoodEntry> _entries = [];
  bool _isLoading = true;

  List<MoodEntry> get entries => _entries;
  bool get isLoading => _isLoading;

  /// Returns the most recent 7 entries, newest first
  List<MoodEntry> get recentEntries {
    final sorted = List<MoodEntry>.from(_entries)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(7).toList();
  }

  MoodProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    _entries = raw.map((s) => MoodEntry.fromJsonString(s)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _entries.map((e) => e.toJsonString()).toList(),
    );
  }

  Future<void> addEntry(MoodType mood, {String? note}) async {
    final entry = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mood: mood,
      timestamp: DateTime.now(),
      note: note,
    );
    _entries.add(entry);
    notifyListeners();
    await _save();
  }

  Future<void> clearAll() async {
    _entries = [];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
