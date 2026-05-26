class WordModel {
  final int? id;
  final String english;
  final String amharic;
  final String wordType;
  final String englishExample;
  final String amharicExample;
  final String phonetic;
  bool isFavorite;

  WordModel({
    this.id,
    required this.english,
    required this.amharic,
    required this.wordType,
    required this.englishExample,
    required this.amharicExample,
    required this.phonetic,
    this.isFavorite = false,
  });

  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'] as int?,
      english: map['english'] as String? ?? '',
      amharic: map['amharic'] as String? ?? '',
      wordType: map['word_type'] as String? ?? '',
      englishExample: map['english_example'] as String? ?? '',
      amharicExample: map['amharic_example'] as String? ?? '',
      phonetic: map['phonetic'] as String? ?? '',
      isFavorite: (map['favorite'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'english': english,
      'amharic': amharic,
      'word_type': wordType,
      'english_example': englishExample,
      'amharic_example': amharicExample,
      'phonetic': phonetic,
      'favorite': isFavorite ? 1 : 0,
    };
  }
}
