import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/db_helper.dart';
import '../../data/models/word_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/tense_model.dart';
import '../../data/models/grammar_model.dart';

class AppProvider with ChangeNotifier {
  bool _isLoading = true;
  bool _isEnglishToAmharic = true;
  bool _isDarkMode = true;
  
  List<CategoryModel> _categories = [];
  List<WordModel> _searchResults = [];
  List<WordModel> _favorites = [];
  List<TenseModel> _tenses = [];
  List<GrammarModel> _grammarLessons = [];
  
  // Translation States
  String _translationInput = '';
  String _translationOutput = '';
  List<WordModel> _translationSegments = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isEnglishToAmharic => _isEnglishToAmharic;
  bool get isDarkMode => _isDarkMode;
  List<CategoryModel> get categories => _categories;
  List<WordModel> get searchResults => _searchResults;
  List<WordModel> get favorites => _favorites;
  List<TenseModel> get tenses => _tenses;
  List<GrammarModel> get grammarLessons => _grammarLessons;
  String get translationInput => _translationInput;
  String get translationOutput => _translationOutput;
  List<WordModel> get translationSegments => _translationSegments;


  // Initialize and load cache
  Future<void> initApp() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load Dark Mode preferences
      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        _isDarkMode = prefs.getBool('is_dark_mode') ?? true;
      } catch (e) {
        // Fallback for platform issues
      }

      final db = DbHelper.instance;
      
      // Load Categories
      final catMaps = await db.getCategories();
      _categories = catMaps.map((m) => CategoryModel.fromMap(m)).toList();

      // Load Tenses
      final tenseMaps = await db.getTenses();
      _tenses = tenseMaps.map((m) => TenseModel.fromMap(m)).toList();

      // Load Grammar
      final grammarMaps = await db.getGrammarLessons();
      _grammarLessons = grammarMaps.map((m) => GrammarModel.fromMap(m)).toList();

      // Load Favorites
      await fetchFavorites();
    } catch (e) {
      // Handle init error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle Theme between Dark and Light mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_dark_mode', _isDarkMode);
    } catch (e) {
      // Fallback for platform issues
    }
  }


  // Set Language Translation Direction
  void toggleLanguageDirection() {
    _isEnglishToAmharic = !_isEnglishToAmharic;
    clearTranslation();
    notifyListeners();
  }

  // Clear translation fields
  void clearTranslation() {
    _translationInput = '';
    _translationOutput = '';
    _translationSegments = [];
    notifyListeners();
  }

  // Live dictionary search
  Future<void> searchDictionary(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    
    final db = DbHelper.instance;
    final results = await db.searchWords(query);
    _searchResults = results.map((m) => WordModel.fromMap(m)).toList();
    notifyListeners();
  }

  // Toggle favorite status of a word
  Future<void> toggleFavorite(WordModel word) async {
    final db = DbHelper.instance;
    word.isFavorite = !word.isFavorite;
    
    // Update Database
    await db.toggleFavorite(word.id!, word.isFavorite);
    
    // Sync with favorites list
    if (word.isFavorite) {
      // Avoid duplicate insert
      if (!_favorites.any((w) => w.id == word.id)) {
        _favorites.add(word);
      }
    } else {
      _favorites.removeWhere((w) => w.id == word.id);
    }
    
    // Update any matching item in search result
    int searchIdx = _searchResults.indexWhere((w) => w.id == word.id);
    if (searchIdx != -1) {
      _searchResults[searchIdx] = word;
    }

    notifyListeners();
  }

  // Reload Favorites from database
  Future<void> fetchFavorites() async {
    final db = DbHelper.instance;
    final favMaps = await db.getFavorites();
    _favorites = favMaps.map((m) => WordModel.fromMap(m)).toList();
    notifyListeners();
  }

  // Get words for specific category
  Future<List<WordModel>> getCategoryWords(int categoryId) async {
    final db = DbHelper.instance;
    final wordMaps = await db.getWordsByCategory(categoryId);
    return wordMaps.map((m) => WordModel.fromMap(m)).toList();
  }

  // Offline Hybrid Translation Logic
  Future<void> translate(String input) async {
    _translationInput = input.trim();
    if (_translationInput.isEmpty) {
      clearTranslation();
      return;
    }

    final db = DbHelper.instance;
    final cleanInput = _translationInput.toLowerCase();
    
    // 1. Direct Phrase Match
    List<Map<String, dynamic>> directResults;
    if (_isEnglishToAmharic) {
      directResults = await db.searchWords(cleanInput);
    } else {
      directResults = await db.searchWords(cleanInput);
    }

    // Try to find exact match
    WordModel? exactMatch;
    for (var res in directResults) {
      final model = WordModel.fromMap(res);
      if (_isEnglishToAmharic && model.english.toLowerCase() == cleanInput) {
        exactMatch = model;
        break;
      } else if (!_isEnglishToAmharic && model.amharic == cleanInput) {
        exactMatch = model;
        break;
      }
    }

    if (exactMatch != null) {
      _translationOutput = _isEnglishToAmharic ? exactMatch.amharic : exactMatch.english;
      _translationSegments = [exactMatch];
      notifyListeners();
      return;
    }

    // 2. Segmented Translation (Word-by-word)
    // Splitting by spaces or standard punctuation
    final List<String> segments = _isEnglishToAmharic 
        ? cleanInput.split(RegExp(r'\s+'))
        : cleanInput.split(RegExp(r'[\s፡\.\,፥]+'));

    List<WordModel> wordsMatched = [];
    List<String> translatedParts = [];

    for (var seg in segments) {
      if (seg.isEmpty) continue;
      
      WordModel? matchedWord;
      
      // Search database for this segment
      final dbResults = await db.searchWords(seg);
      
      for (var res in dbResults) {
        final model = WordModel.fromMap(res);
        if (_isEnglishToAmharic && model.english.toLowerCase() == seg) {
          matchedWord = model;
          break;
        } else if (!_isEnglishToAmharic && model.amharic == seg) {
          matchedWord = model;
          break;
        }
      }

      // Amharic Morphological Suffix/Prefix Stemmer (if not found in Amharic mode)
      if (!_isEnglishToAmharic && matchedWord == null) {
        matchedWord = await _stemAmharicWord(seg, db);
      }

      if (matchedWord != null) {
        wordsMatched.add(matchedWord);
        translatedParts.add(_isEnglishToAmharic ? matchedWord.amharic : matchedWord.english);
      } else {
        // Fallback for untranslatable tokens
        translatedParts.add("[$seg]");
      }
    }

    _translationOutput = translatedParts.join(' ');
    _translationSegments = wordsMatched;
    notifyListeners();
  }

  // Quick morphological stemmer for Amharic prefixes
  Future<WordModel?> _stemAmharicWord(String word, DbHelper db) async {
    // List of common Amharic prefixes
    final prefixes = ['የ', 'በ', 'ከ', 'ለ', 'ስለ', 'እየ', 'ማ'];
    
    for (var prefix in prefixes) {
      if (word.startsWith(prefix) && word.length > prefix.length) {
        final stem = word.substring(prefix.length);
        final results = await db.searchWords(stem);
        
        for (var res in results) {
          final model = WordModel.fromMap(res);
          if (model.amharic == stem) {
            return model; // Found stem!
          }
        }
      }
    }
    
    return null; // No match found
  }
}
