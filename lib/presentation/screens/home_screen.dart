import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/word_card.dart';
import 'translator_screen.dart';
import 'categories_screen.dart';
import 'education_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Define a static "Word of the Day" for offline demonstration
  final WordModel _wordOfTheDay = WordModel(
    id: 999,
    english: 'resilience',
    amharic: 'ፅናት',
    word_type: 'Noun',
    english_example: 'She showed great resilience in overcoming the challenges.',
    amharic_example: 'ፈተናዎቹን በማለፍ ረገድ ታላቅ ፅናት አሳይታለች።',
    phonetic: 'ts\'inat',
    isFavorite: false,
  );

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Scaffold(
      body: Stack(
        children: [
          // Elegant decorative background gradients
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradStart.withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradEnd.withOpacity(0.12),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Glass Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FidelTranslate',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              foreground: Paint()
                                ..shader = const LinearGradient(
                                  colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd],
                                ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                            ),
                          ),
                          Text(
                            'Offline Amharic & English Hub',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white30 : Colors.black38,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      // Theme Switcher Button
                      IconButton(
                        icon: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          color: isDark ? AppTheme.goldAccent : AppTheme.primaryGradStart,
                        ),
                        onPressed: () => provider.toggleTheme(),
                      ),
                    ],
                  ),
                ),

                // Unified Dictionary Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    borderRadius: BorderRadius.circular(16),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(fontSize: 16),
                      onChanged: (val) => provider.searchDictionary(val),
                      decoration: InputDecoration(
                        hintText: 'Search English or Amharic...',
                        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                        border: InputBorder.none,
                        icon: const Icon(Icons.search, color: AppTheme.primaryGradStart),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.grey),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.searchDictionary('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),

                // Content Area
                Expanded(
                  child: _searchController.text.isNotEmpty
                      ? _buildSearchResults(provider)
                      : _buildDashboard(context, provider),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widgets representing the Dictionary search results list
  Widget _buildSearchResults(AppProvider provider) {
    if (provider.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No words found matching that query',
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            const Text(
              'Make sure spelling is correct.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: provider.searchResults.length,
      itemBuilder: (context, index) {
        final word = provider.searchResults[index];
        return WordCard(word: word);
      },
    );
  }

  // Dashboard components shown when not searching
  Widget _buildDashboard(BuildContext context, AppProvider provider) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        // Premium Word of the Day
        GestureDetector(
          onTap: () {
            // Expand details inside Dialog or push screen
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppTheme.primaryGradStart, AppTheme.primaryGradEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGradStart.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Word of the Day',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.lightbulb, color: AppTheme.goldAccent, size: 22),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _wordOfTheDay.english,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '/${_wordOfTheDay.phonetic}/ • ${_wordOfTheDay.wordType}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _wordOfTheDay.amharic,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.goldAccent,
                      fontFamily: 'Noto Serif Ethiopic',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"${_wordOfTheDay.englishExample}"',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Navigation Options Title
        const Text(
          'Quick Modules',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),

        // Grid Menu Options
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            _buildGridItem(
              context,
              title: 'Translator',
              amTitle: 'ተርጓሚ',
              icon: Icons.g_translate_rounded,
              color: AppTheme.primaryGradStart,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TranslatorScreen()),
              ),
            ),
            _buildGridItem(
              context,
              title: 'Categories',
              amTitle: 'ቃላት በምድብ',
              icon: Icons.category,
              color: AppTheme.primaryGradEnd,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
              ),
            ),
            _buildGridItem(
              context,
              title: 'Education',
              amTitle: 'ትምህርት',
              icon: Icons.school,
              color: AppTheme.greenAccent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EducationScreen()),
              ),
            ),
            _buildGridItem(
              context,
              title: 'Bookmarks',
              amTitle: 'የተቀመጡ',
              icon: Icons.bookmark,
              color: AppTheme.goldAccent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // Dashboard Card widget item
  Widget _buildGridItem(
    BuildContext context, {
    required String title,
    required String amTitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              amTitle,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Noto Serif Ethiopic',
                color: isDark ? Colors.white55 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
