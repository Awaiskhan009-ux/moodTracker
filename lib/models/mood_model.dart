import 'dart:convert';
import 'package:flutter/material.dart';

enum MoodType { ecstatic, happy, neutral, sad, awful }

extension MoodTypeExtension on MoodType {
  String get label {
    switch (this) {
      case MoodType.ecstatic:
        return 'Ecstatic';
      case MoodType.happy:
        return 'Happy';
      case MoodType.neutral:
        return 'Neutral';
      case MoodType.sad:
        return 'Sad';
      case MoodType.awful:
        return 'Awful';
    }
  }

  Color get color {
    switch (this) {
      case MoodType.ecstatic:
        return const Color(0xFFFFD700);
      case MoodType.happy:
        return const Color(0xFF4CAF50);
      case MoodType.neutral:
        return const Color(0xFF64B5F6);
      case MoodType.sad:
        return const Color(0xFFFF8A65);
      case MoodType.awful:
        return const Color(0xFFEF5350);
    }
  }

  String get emoji {
    switch (this) {
      case MoodType.ecstatic:
        return '🌟';
      case MoodType.happy:
        return '😊';
      case MoodType.neutral:
        return '😐';
      case MoodType.sad:
        return '😢';
      case MoodType.awful:
        return '😖';
    }
  }

  int get index2 {
    return MoodType.values.indexOf(this);
  }
}

class MoodEntry {
  final String id;
  final MoodType mood;
  final DateTime timestamp;
  final String? note;

  MoodEntry({
    required this.id,
    required this.mood,
    required this.timestamp,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood.name,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'],
      mood: MoodType.values.firstWhere((e) => e.name == json['mood']),
      timestamp: DateTime.parse(json['timestamp']),
      note: json['note'],
    );
  }

  String toJsonString() => jsonEncode(toJson());
  factory MoodEntry.fromJsonString(String s) =>
      MoodEntry.fromJson(jsonDecode(s));
}
