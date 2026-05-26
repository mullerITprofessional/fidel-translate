import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/category_model.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/word_card.dart';

class CategoryDetailScreen extends StatefulWidget {
  final CategoryModel category;

  const CategoryDetailScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  List<WordModel> _words = [];
  List<WordModel> _filteredWords = [];
  bool _isLoading = true;
  final TextEditingController _filterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _loadWords() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final words = await provider.getCategoryWords(widget.category.id);
    setState(() {
      _words = words;
      _filteredWords = words;
      _isLoading = false;
    });
  }

  void _filterWords(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _filteredWords = _words;
      });
      return;
    }
    
    final cleanQuery = query.trim().toLowerCase();
    setState(() {
      _filteredWords = _words.where((w) {
        return w.english.toLowerCase().contains(cleanQuery) ||
               w.amharic.contains(cleanQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(widget.category.nameEn),
            Text(
              widget.category.nameAm,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'Noto Serif Ethiopic',
                color: Colors.white55,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Category Local Search Filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: GlassContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      borderRadius: BorderRadius.circular(12),
                      margin: EdgeInsets.zero,
                      child: TextField(
                        controller: _filterController,
                        onChanged: _filterWords,
                        decoration: InputDecoration(
                          hintText: 'Search in this category...',
                          hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
                          border: InputBorder.none,
                          icon: const Icon(Icons.filter_list, color: AppTheme.primaryGradStart),
                          suffixIcon: _filterController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _filterController.clear();
                                    _filterWords('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),

                  // Words List
                  Expanded(
                    child: _filteredWords.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.category_outlined, size: 48, color: Colors.grey),
                                const SizedBox(height: 12),
                                Text(
                                  'No vocabulary words found',
                                  style: TextStyle(color: Colors.grey[500], fontSize: 14),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: _filteredWords.length,
                            itemBuilder: (context, index) {
                              final word = _filteredWords[index];
                              return WordCard(word: word);
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
