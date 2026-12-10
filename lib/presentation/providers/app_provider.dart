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
  List<WordModel> _allWords = [];
  List<WordModel> _searchResults = [];
  List<WordModel> _favorites = [];
  List<TenseModel> _tenses = [];
  List<GrammarModel> _grammarLessons = [];
  
  // Translation States
  String _translationInput = '';
  String _translationOutput = '';
  List<WordModel> _translationSegments = [];

  // Gamification States (AI Super App Redesign)
  int _xpPoints = 120;
  int _dailyStreak = 7;
  List<String> _unlockedBadges = ['Word Master 🏆', 'Fast Learner ⚡'];
  
  // Search History & Predictive Suggestions
  List<String> _searchHistory = ['resilience', 'cap', 'metaphysical'];
  String? _spellingSuggestion;
  int _dictionarySearchRequestId = 0;
  int _translationRequestId = 0;

  // Getters
  bool get isLoading => _isLoading;
  bool get isEnglishToAmharic => _isEnglishToAmharic;
  bool get isDarkMode => _isDarkMode;
  List<CategoryModel> get categories => _categories;
  List<WordModel> get allWords => _allWords;
  List<WordModel> get searchResults => _searchResults;
  List<WordModel> get favorites => _favorites;
  List<TenseModel> get tenses => _tenses;
  List<GrammarModel> get grammarLessons => _grammarLessons;
  String get translationInput => _translationInput;
  String get translationOutput => _translationOutput;
  List<WordModel> get translationSegments => _translationSegments;

  int get xpPoints => _xpPoints;
  int get dailyStreak => _dailyStreak;
  List<String> get unlockedBadges => _unlockedBadges;
  List<String> get searchHistory => _searchHistory;
  String? get spellingSuggestion => _spellingSuggestion;

  // Initialize and load cache
  Future<void> initApp() async {
    _isLoading = true;
    notifyListeners();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('is_dark_mode') ?? true;
      _xpPoints = prefs.getInt('xp_points') ?? 120;
      _dailyStreak = prefs.getInt('daily_streak') ?? 7;
      _unlockedBadges = prefs.getStringList('unlocked_badges') ?? ['Word Master 🏆', 'Fast Learner ⚡'];
      _searchHistory = prefs.getStringList('search_history') ?? ['resilience', 'cap', 'metaphysical'];

      final db = DbHelper.instance;
      
      // Load Categories
      final catMaps = await db.getCategories();
      _categories = catMaps.map((m) => CategoryModel.fromMap(m)).toList();

      // Load All Words
      final wordMaps = await db.getAllWords();
      _allWords = wordMaps.map((m) => WordModel.fromMap(m)).toList();
      _searchResults = List.from(_allWords); // Initial value shows all words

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
      // Fallback
    }
  }

  // Set Language Translation Direction
  void toggleLanguageDirection() {
    _translationRequestId++;
    _isEnglishToAmharic = !_isEnglishToAmharic;
    clearTranslation();
    notifyListeners();
  }

  // Clear translation fields
  void clearTranslation() {
    _translationRequestId++;
    _translationInput = '';
    _translationOutput = '';
    _translationSegments = [];
    notifyListeners();
  }

  // Live dictionary search with AI-like autocorrect suggestion and history tracking
  Future<void> searchDictionary(String query) async {
    final requestId = ++_dictionarySearchRequestId;
    _spellingSuggestion = null;
    
    if (query.trim().isEmpty) {
      _searchResults = List.from(_allWords);
      notifyListeners();
      return;
    }
    
    final db = DbHelper.instance;
    final results = await db.searchWords(query);
    if (requestId != _dictionarySearchRequestId) return;
    _searchResults = results.map((m) => WordModel.fromMap(m)).toList();
    
    // TYPO AUTO-CORRECT SUGGESTION (Levenshtein Distance Offline Matcher)
    if (_searchResults.isEmpty) {
      final cleanQuery = query.trim().toLowerCase();
      String? bestMatch;
      int minDistance = 999;
      
      for (var word in _allWords) {
        final dist = _levenshteinDistance(cleanQuery, word.english.toLowerCase());
        if (dist < minDistance && dist <= 2) {
          minDistance = dist;
          bestMatch = word.english;
        }
      }
      _spellingSuggestion = bestMatch;
    }
    
    notifyListeners();
  }

  // Levenshtein Distance Algorithm for Offline Autocorrect
  int _levenshteinDistance(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    List<int> v0 = List<int>.generate(t.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(t.length + 1, 0);

    for (int i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < t.length; j++) {
        int cost = (s[i] == t[j]) ? 0 : 1;
        v1[j + 1] = _min3(v1[j] + 1, v0[j + 1] + 1, v0[j] + cost);
      }
      for (int j = 0; j < v0.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v0[t.length];
  }

  int _min3(int a, int b, int c) {
    int m = a < b ? a : b;
    return m < c ? m : c;
  }

  // Gamification Actions
  Future<void> addXp(int amount) async {
    _xpPoints += amount;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt('xp_points', _xpPoints);
    } catch (e) {
      // Fallback
    }
  }

  Future<void> unlockBadge(String badge) async {
    if (!_unlockedBadges.contains(badge)) {
      _unlockedBadges.add(badge);
      notifyListeners();
      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('unlocked_badges', _unlockedBadges);
      } catch (e) {
        // Fallback
      }
    }
  }

  Future<void> incrementStreak() async {
    _dailyStreak += 1;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt('daily_streak', _dailyStreak);
    } catch (e) {
      // Fallback
    }
  }

  // Search History Management
  Future<void> addToSearchHistory(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;
    
    _searchHistory.remove(cleanQuery);
    _searchHistory.insert(0, cleanQuery);
    if (_searchHistory.length > 8) {
      _searchHistory = _searchHistory.sublist(0, 8);
    }
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('search_history', _searchHistory);
    } catch (e) {
      // Fallback
    }
  }

  Future<void> clearSearchHistory() async {
    _searchHistory = [];
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('search_history', []);
    } catch (e) {
      // Fallback
    }
  }

  // Toggle favorite status of a word
  Future<void> toggleFavorite(WordModel word) async {
    final db = DbHelper.instance;
    word.isFavorite = !word.isFavorite;
    
    // Update Database
    await db.toggleFavorite(word.id!, word.isFavorite);
    
    // Sync with favorites list
    if (word.isFavorite) {
      if (!_favorites.any((w) => w.id == word.id)) {
        _favorites.add(word);
        addXp(10); // Reward 10 XP for bookmarking!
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

  // Offline dictionary-assisted translation. Request sequencing prevents
  // slower database lookups from replacing the result for newer input.
  Future<void> translate(String input) async {
    final requestId = ++_translationRequestId;
    final direction = _isEnglishToAmharic;
    _translationInput = input.trim();

    if (_translationInput.isEmpty) {
      _translationOutput = '';
      _translationSegments = [];
      notifyListeners();
      return;
    }

    final db = DbHelper.instance;
    final cleanInput = direction
        ? _translationInput.toLowerCase()
        : _translationInput;

    final directResults = await db.searchWords(cleanInput);
    if (requestId != _translationRequestId || direction != _isEnglishToAmharic) {
      return;
    }

    WordModel? exactMatch;
    for (final result in directResults) {
      final model = WordModel.fromMap(result);
      final matches = direction
          ? model.english.trim().toLowerCase() == cleanInput
          : model.amharic.trim() == cleanInput;
      if (matches) {
        exactMatch = model;
        break;
      }
    }

    if (exactMatch != null) {
      _translationOutput = direction ? exactMatch.amharic : exactMatch.english;
      _translationSegments = [exactMatch];
      notifyListeners();
      return;
    }

    final segments = direction
        ? cleanInput.split(RegExp(r'\\s+'))
        : cleanInput.split(RegExp(r'[\\s፡።፣፥፤፦፧፨]+'));

    final matchedWords = <WordModel>[];
    final translatedParts = <String>[];

    for (final segment in segments) {
      if (segment.isEmpty) continue;

      final results = await db.searchWords(segment);
      if (requestId != _translationRequestId || direction != _isEnglishToAmharic) {
        return;
      }

      WordModel? matchedWord;
      for (final result in results) {
        final model = WordModel.fromMap(result);
        final matches = direction
            ? model.english.trim().toLowerCase() == segment
            : model.amharic.trim() == segment;
        if (matches) {
          matchedWord = model;
          break;
        }
      }

      if (!direction && matchedWord == null) {
        matchedWord = await _stemAmharicWord(segment, db);
        if (requestId != _translationRequestId ||
            direction != _isEnglishToAmharic) {
          return;
        }
      }

      if (matchedWord != null) {
        matchedWords.add(matchedWord);
        translatedParts.add(direction ? matchedWord.amharic : matchedWord.english);
      } else {
        translatedParts.add('[$segment]');
      }
    }

    if (requestId != _translationRequestId || direction != _isEnglishToAmharic) {
      return;
    }

    _translationOutput = translatedParts.join(' ');
    _translationSegments = matchedWords;
    notifyListeners();
  }

  // Basic prefix fallback only; this is not a full Amharic morphological analyzer.
  Future<WordModel?> _stemAmharicWord(String word, DbHelper db) async {
    const prefixes = ['ስለ', 'እየ', 'የ', 'በ', 'ከ', 'ለ', 'ማ'];

    for (final prefix in prefixes) {
      if (word.startsWith(prefix) && word.length > prefix.length) {
        final stem = word.substring(prefix.length);
        final results = await db.searchWords(stem);

        for (final result in results) {
          final model = WordModel.fromMap(result);
          if (model.amharic.trim() == stem) return model;
        }
      }
    }

    return null;
  }
}
