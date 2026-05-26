import 'dart:convert';

class GrammarModel {
  final int? id;
  final String titleEn;
  final String titleAm;
  final String section;
  final String contentEn;
  final String contentAm;
  final List<GrammarExample> examples;

  GrammarModel({
    this.id,
    required this.titleEn,
    required this.titleAm,
    required this.section,
    required this.contentEn,
    required this.contentAm,
    required this.examples,
  });

  factory GrammarModel.fromMap(Map<String, dynamic> map) {
    List<GrammarExample> parsedExamples = [];
    if (map['examples_json'] != null) {
      try {
        final List<dynamic> decoded = jsonDecode(map['examples_json'] as String);
        parsedExamples = decoded.map((e) => GrammarExample.fromMap(e as Map<String, dynamic>)).toList();
      } catch (e) {
        // Fallback for parsing errors
      }
    }
    return GrammarModel(
      id: map['id'] as int?,
      titleEn: map['title_en'] as String? ?? '',
      titleAm: map['title_am'] as String? ?? '',
      section: map['section'] as String? ?? '',
      contentEn: map['content_en'] as String? ?? '',
      contentAm: map['content_am'] as String? ?? '',
      examples: parsedExamples,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title_en': titleEn,
      'title_am': titleAm,
      'section': section,
      'content_en': contentEn,
      'content_am': contentAm,
      'examples_json': jsonEncode(examples.map((e) => e.toMap()).toList()),
    };
  }
}

class GrammarExample {
  final String english;
  final String amharic;
  final String notes;

  GrammarExample({
    required this.english,
    required this.amharic,
    required this.notes,
  });

  factory GrammarExample.fromMap(Map<String, dynamic> map) {
    return GrammarExample(
      english: map['en'] as String? ?? '',
      amharic: map['am'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'en': english,
      'am': amharic,
      'notes': notes,
    };
  }
}
