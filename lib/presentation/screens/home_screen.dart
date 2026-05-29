import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import '../../core/tts_helper.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/word_card.dart';
import 'categories_screen.dart';
import 'education_screen.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _translatorInputController = TextEditingController();
  int _currentIndex = 0; // Bottom navigation index
  int _homeSubIndex = 0; // 0 for Dictionary, 1 for Translator
  bool _searchHasFocus = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _searchHasFocus = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _translatorInputController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _speakText(BuildContext context, String text, bool isEnglish) async {
    if (text.isEmpty) return;
    if (isEnglish) {
      await TtsHelper.instance.speakEnglish(text);
    } else {
      bool success = await TtsHelper.instance.speakAmharic(text);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Amharic speech engine not found. Read spelling details below.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _copyToClipboard(BuildContext context, String text) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Simulated AI Voice Input modal sheet
  void _startVoiceInput(AppProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: provider.isDarkMode ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future.delayed(const Duration(milliseconds: 2200), () {
              if (mounted) {
                Navigator.pop(context);
                // Simulate detecting a word
                final testWords = ['resilience', 'cap', 'metaphysical', 'greet', 'beautiful'];
                final recognized = (testWords..shuffle()).first;
                
                _searchController.text = recognized;
                provider.searchDictionary(recognized);
                provider.addToSearchHistory(recognized);
                
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text('Voice input recognized: "$recognized" 🎙️'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppTheme.primaryGradStart,
                  ),
                );
              }
            });

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              height: 280,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Listening Offline...',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: provider.isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Speak now (try "resilience" or "greet")',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  // Pulse micro-animation indicator
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryGradStart.withOpacity(0.15),
                    ),
                    child: const Icon(
                      Icons.mic,
                      size: 36,
                      color: AppTheme.primaryGradStart,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Custom premium glassmorphic bottom nav button
  Widget _buildBottomNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd],
                      )
                    : null,
                color: isSelected ? null : Colors.transparent,
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? Colors.white 
                    : (isDark ? Colors.white30 : Colors.black38),
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? AppTheme.primaryGradStart
                    : (isDark ? Colors.white54 : Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    Widget getActiveBody() {
      switch (_currentIndex) {
        case 0:
          return _buildHomeDashboard(provider);
        case 1:
          return const CategoriesScreen();
        case 2:
          return const EducationScreen();
        case 3:
          return const FavoritesScreen();
        case 4:
          return const AboutScreen();
        default:
          return _buildHomeDashboard(provider);
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background soft ambient glows
          Positioned(
            top: -120,
            right: -60,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradStart.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -120,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradEnd.withOpacity(0.06),
              ),
            ),
          ),
          getActiveBody(),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 12, right: 12),
        child: GlassContainer(
          borderRadius: BorderRadius.circular(22),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          margin: EdgeInsets.zero,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(0, Icons.home_rounded, 'Home', isDark),
              _buildBottomNavItem(1, Icons.category_rounded, 'Categories', isDark),
              _buildBottomNavItem(2, Icons.school_rounded, 'Education', isDark),
              _buildBottomNavItem(3, Icons.bookmark_rounded, 'Bookmarks', isDark),
              _buildBottomNavItem(4, Icons.info_rounded, 'About', isDark),
            ],
          ),
        ),
      ),
    );
  }

  // Combined Home Dashboard (Dictionary & Translator Sliding Tabs)
  Widget _buildHomeDashboard(AppProvider provider) {
    final isDark = provider.isDarkMode;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header (Fusion Logo & Theme Switcher)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'app_logo',
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? Colors.white12 : Colors.black12,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryGradStart.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.5),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FidelTranslate',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit',
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd],
                              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                          ),
                        ),
                        Text(
                          'Offline Amharic-English Hub',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.white38 : Colors.black38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: isDark ? AppTheme.goldAccent : AppTheme.primaryGradStart,
                  ),
                  onPressed: () => provider.toggleTheme(),
                ),
              ],
            ),
          ),

          // Sliding Segmented Tab Control (Dictionary | Translator)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white10 : Colors.black12,
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _homeSubIndex = 0),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: _homeSubIndex == 0
                              ? const LinearGradient(colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd])
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.book,
                              size: 16,
                              color: _homeSubIndex == 0 ? Colors.white : (isDark ? Colors.white54 : Colors.black54),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Dictionary',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _homeSubIndex == 0 ? Colors.white : (isDark ? Colors.white.withOpacity(0.7) : Colors.black.withOpacity(0.7)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _homeSubIndex = 1),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: _homeSubIndex == 1
                              ? const LinearGradient(colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd])
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.translate,
                              size: 16,
                              color: _homeSubIndex == 1 ? Colors.white : (isDark ? Colors.white54 : Colors.black54),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Translator',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _homeSubIndex == 1 ? Colors.white : (isDark ? Colors.white.withOpacity(0.7) : Colors.black.withOpacity(0.7)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Subview Render
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _homeSubIndex == 0 
                  ? _buildDictionarySubView(provider) 
                  : _buildTranslatorSubView(provider),
            ),
          ),
        ],
      ),
    );
  }

  // SUBVIEW 1: Interactive Dictionary Tab
  Widget _buildDictionarySubView(AppProvider provider) {
    final isDark = provider.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Greeting & Streak / XP strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryGradStart.withOpacity(0.12),
                        ),
                        child: const Icon(
                          Icons.face_retouching_natural_rounded,
                          color: AppTheme.primaryGradStart,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Hello, Mulugeta Hailu! ✨',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                  // Streak widget
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.goldAccent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.goldAccent.withOpacity(0.15),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥 ', style: TextStyle(fontSize: 12)),
                        Text(
                          '${provider.dailyStreak} Days',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.goldAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // XP Progress Bar
              Row(
                children: [
                  const Icon(Icons.stars, color: AppTheme.primaryGradStart, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (provider.xpPoints % 100) / 100,
                        backgroundColor: isDark ? Colors.white12 : Colors.black12,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGradStart),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${provider.xpPoints} XP',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryGradStart),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Animated Search Input Field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: _searchHasFocus ? [
                BoxShadow(
                  color: AppTheme.primaryGradStart.withOpacity(0.22),
                  blurRadius: 10,
                  spreadRadius: 1,
                )
              ] : [],
            ),
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              borderRadius: BorderRadius.circular(16),
              margin: EdgeInsets.zero,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (val) => provider.searchDictionary(val),
                decoration: InputDecoration(
                  hintText: 'Search English or Amharic offline...',
                  border: InputBorder.none,
                  icon: const Icon(Icons.search_rounded, color: AppTheme.primaryGradStart),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            provider.searchDictionary('');
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.mic_none_outlined, color: AppTheme.primaryGradStart, size: 20),
                        onPressed: () => _startVoiceInput(provider),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Auto-correct spelling suggestion chip
        if (provider.spellingSuggestion != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                const Text(
                  'Did you mean? ',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                GestureDetector(
                  onTap: () {
                    final suggestion = provider.spellingSuggestion!;
                    _searchController.text = suggestion;
                    provider.searchDictionary(suggestion);
                    provider.addToSearchHistory(suggestion);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGradStart.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryGradStart.withOpacity(0.2)),
                    ),
                    child: Text(
                      provider.spellingSuggestion!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGradStart,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Conditionally show Dictionary List or Welcome Dashboard details
        Expanded(
          child: _searchController.text.isNotEmpty
              ? _buildSearchResults(provider)
              : _buildHomeDictionaryMain(provider),
        ),
      ],
    );
  }

  // Dashboard state when Search is Empty (Word of Day, Recent Searches, Continue learning)
  Widget _buildHomeDictionaryMain(AppProvider provider) {
    final isDark = provider.isDarkMode;

    // Fixed / static premium Word of the Day
    final wordOfDay = WordModel(
      english: 'resilience',
      amharic: 'ጽናት',
      wordType: 'noun',
      englishExample: 'She showed great resilience during the tough exams.',
      amharicExample: 'በከባዱ ፈተና ወቅት ታላቅ ጽናት አሳይታለች።',
      phonetic: 'rɪˈzɪliəns',
      isFavorite: false,
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 84), // Avoid bottom navigation overlap
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Premium Word of the Day Glass Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.wb_sunny_outlined, color: AppTheme.goldAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Word of the Day',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  margin: EdgeInsets.zero,
                  gradientColors: isDark
                      ? [AppTheme.primaryGradStart.withOpacity(0.06), AppTheme.primaryGradEnd.withOpacity(0.12)]
                      : [AppTheme.primaryGradStart.withOpacity(0.04), AppTheme.primaryGradEnd.withOpacity(0.04)],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wordOfDay.english,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                              Text(
                                '/${wordOfDay.phonetic}/ • ${wordOfDay.wordType}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.volume_up, color: Colors.blueAccent),
                                onPressed: () => TtsHelper.instance.speakEnglish(wordOfDay.english),
                              ),
                              IconButton(
                                icon: const Icon(Icons.bookmark_outline, color: AppTheme.goldAccent),
                                onPressed: () => provider.toggleFavorite(wordOfDay),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        wordOfDay.amharic,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.goldAccent,
                          fontFamily: 'Noto Serif Ethiopic',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wordOfDay.englishExample,
                              style: const TextStyle(fontSize: 13, height: 1.4),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              wordOfDay.amharicExample,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.goldAccent,
                                fontFamily: 'Noto Serif Ethiopic',
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Recent Searches History
          if (provider.searchHistory.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recently Searched',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () => provider.clearSearchHistory(),
                    child: const Text('Clear All', style: TextStyle(fontSize: 12, color: AppTheme.primaryGradStart)),
                  ),
                ],
              ),
            ),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: provider.searchHistory.length,
                itemBuilder: (context, index) {
                  final word = provider.searchHistory[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(word, style: const TextStyle(fontSize: 12)),
                      backgroundColor: isDark ? Colors.white.withOpacity(0.04) : Colors.grey[200],
                      onPressed: () {
                        _searchController.text = word;
                        provider.searchDictionary(word);
                      },
                    ),
                  );
                },
              ),
            ),
          ],

          // 3. Complete Lexical Words (A-Z Scroll List)
          const Padding(
            padding: EdgeInsets.only(left: 16.0, right: 16.0, top: 22.0, bottom: 8.0),
            child: Row(
              children: [
                Icon(Icons.sort_by_alpha, color: AppTheme.primaryGradStart, size: 18),
                SizedBox(width: 8),
                Text(
                  'Vocabulary Lexicon (A-Z List)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              ],
            ),
          ),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.allWords.length,
            itemBuilder: (context, index) {
              final w = provider.allWords[index];
              return WordCard(word: w);
            },
          ),
        ],
      ),
    );
  }

  // Search Results layout
  Widget _buildSearchResults(AppProvider provider) {
    if (provider.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No words found offline',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'Ensure correct spelling or try voice input.',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 84),
      itemCount: provider.searchResults.length,
      itemBuilder: (context, index) {
        final word = provider.searchResults[index];
        return WordCard(word: word);
      },
    );
  }

  // SUBVIEW 2: Interactive Translator Tab (Embedded details from TranslatorScreen)
  Widget _buildTranslatorSubView(AppProvider provider) {
    final isEnToAm = provider.isEnglishToAmharic;
    final isDark = provider.isDarkMode;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          // Language Swapper control
          GlassContainer(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            borderRadius: BorderRadius.circular(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  isEnToAm ? 'English' : 'አማርኛ (Amharic)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppTheme.primaryGradStart,
                    size: 26,
                  ),
                  onPressed: () {
                    provider.toggleLanguageDirection();
                    _translatorInputController.clear();
                  },
                ),
                Text(
                  isEnToAm ? 'አማርኛ (Amharic)' : 'English',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),

          // Input field Card
          GlassContainer(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEnToAm ? 'English Text' : 'አማርኛ ጽሑፍ',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white38 : Colors.black45,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_translatorInputController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () {
                          _translatorInputController.clear();
                          provider.clearTranslation();
                        },
                      ),
                  ],
                ),
                TextField(
                  controller: _translatorInputController,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 17),
                  textInputAction: TextInputAction.done,
                  onChanged: (val) => provider.translate(val),
                  decoration: InputDecoration(
                    hintText: isEnToAm ? 'Enter text to translate...' : 'የሚተረጎም ጽሑፍ ያስገቡ...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: isDark ? Colors.white24 : Colors.black26),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.volume_up, color: Colors.grey, size: 20),
                      onPressed: () => _speakText(
                        context,
                        _translatorInputController.text,
                        isEnToAm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Output field Card
          if (provider.translationOutput.isNotEmpty)
            GlassContainer(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              gradientColors: isDark
                  ? [AppTheme.primaryGradStart.withOpacity(0.06), AppTheme.primaryGradEnd.withOpacity(0.12)]
                  : [AppTheme.primaryGradStart.withOpacity(0.03), AppTheme.primaryGradEnd.withOpacity(0.03)],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEnToAm ? 'Amharic Translation' : 'English Translation',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white38 : Colors.black45,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    provider.translationOutput,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isEnToAm ? AppTheme.goldAccent : (isDark ? Colors.white : Colors.black87),
                      fontFamily: isEnToAm ? 'Noto Serif Ethiopic' : 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy, color: AppTheme.primaryGradStart, size: 18),
                        onPressed: () => _copyToClipboard(context, provider.translationOutput),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up, color: AppTheme.primaryGradEnd, size: 18),
                        onPressed: () => _speakText(
                          context,
                          provider.translationOutput,
                          !isEnToAm,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Word morphological breakdown results
          if (provider.translationSegments.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.layers, color: AppTheme.goldAccent, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Morphological Breakdown',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.translationSegments.length,
              itemBuilder: (context, index) {
                final segmentWord = provider.translationSegments[index];
                return WordCard(word: segmentWord);
              },
            ),
          ],
        ],
      ),
    );
  }
}
