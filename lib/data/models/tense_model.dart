import 'dart:convert';

class TenseModel {
  final int? id;
  final String tenseName;
  final String formula;
  final String descriptionEn;
  final String descriptionAm;
  final List<TenseExample> examples;

  TenseModel({
    this.id,
    required this.tenseName,
    required this.formula,
    required this.descriptionEn,
    required this.descriptionAm,
    required this.examples,
  });

  factory TenseModel.fromMap(Map<String, dynamic> map) {
    List<TenseExample> parsedExamples = [];
    if (map['examples_json'] != null) {
      try {
        final List<dynamic> decoded = jsonDecode(map['examples_json'] as String);
        parsedExamples = decoded.map((e) => TenseExample.fromMap(e as Map<String, dynamic>)).toList();
      } catch (e) {
        // Fallback for parsing errors
      }
    }
    return TenseModel(
      id: map['id'] as int?,
      tenseName: map['tense_name'] as String? ?? '',
      formula: map['formula'] as String? ?? '',
      descriptionEn: map['description_en'] as String? ?? '',
      descriptionAm: map['description_am'] as String? ?? '',
      examples: parsedExamples,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tense_name': tenseName,
      'formula': formula,
      'description_en': descriptionEn,
      'description_am': descriptionAm,
      'examples_json': jsonEncode(examples.map((e) => e.toMap()).toList()),
    };
  }
}

class TenseExample {
  final String english;
  final String amharic;
  final String explanation;

  TenseExample({
    required this.english,
    required this.amharic,
    required this.explanation,
  });

  factory TenseExample.fromMap(Map<String, dynamic> map) {
    return TenseExample(
      english: map['en'] as String? ?? '',
      amharic: map['am'] as String? ?? '',
      explanation: map['explanation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'en': english,
      'am': amharic,
      'explanation': explanation,
    };
  }
}
