import 'package:flutter/material.dart';

/// User-editable category (extends the fixed enum with custom ones)
class AppCategory {
  final String id;       // 'saude', 'trabalho', ... or custom UUID
  String label;
  String emoji;
  int colorValue;        // 0xFFRRGGBB
  bool isBuiltIn;        // built-in categories can't be deleted

  AppCategory({
    required this.id,
    required this.label,
    required this.emoji,
    required this.colorValue,
    this.isBuiltIn = false,
  });

  Color get color => Color(colorValue);

  AppCategory copyWith({
    String? label,
    String? emoji,
    int? colorValue,
  }) =>
      AppCategory(
        id: id,
        label: label ?? this.label,
        emoji: emoji ?? this.emoji,
        colorValue: colorValue ?? this.colorValue,
        isBuiltIn: isBuiltIn,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'emoji': emoji,
        'colorValue': colorValue,
        'isBuiltIn': isBuiltIn,
      };

  factory AppCategory.fromJson(Map<String, dynamic> j) => AppCategory(
        id: j['id'] as String,
        label: j['label'] as String,
        emoji: j['emoji'] as String,
        colorValue: j['colorValue'] as int,
        isBuiltIn: j['isBuiltIn'] as bool? ?? false,
      );

  // ─── Default built-in categories ─────────────────────────────────────────

  static List<AppCategory> get defaults => [
        AppCategory(id: 'saude',    label: 'Saúde',    emoji: '💪', colorValue: 0xFF4ADE80, isBuiltIn: true),
        AppCategory(id: 'trabalho', label: 'Trabalho', emoji: '💼', colorValue: 0xFF60A5FA, isBuiltIn: true),
        AppCategory(id: 'estudo',   label: 'Estudo',   emoji: '📚', colorValue: 0xFFFBBF24, isBuiltIn: true),
        AppCategory(id: 'lazer',    label: 'Lazer',    emoji: '🎮', colorValue: 0xFFF472B6, isBuiltIn: true),
        AppCategory(id: 'social',   label: 'Social',   emoji: '👥', colorValue: 0xFFA78BFA, isBuiltIn: true),
        AppCategory(id: 'pessoal',  label: 'Pessoal',  emoji: '✨', colorValue: 0xFF34D399, isBuiltIn: true),
      ];
}
