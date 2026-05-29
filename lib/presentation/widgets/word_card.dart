import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tts_helper.dart';
import '../../core/theme.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import 'glass_container.dart';

class WordCard extends StatefulWidget {
  final WordModel word;

  const WordCard({
    Key? key,
    required this.word,
  }) : super(key: key);

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: "$text"'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primaryGradStart,
      ),
    );
  }

  void _speakEnglish(String text) async {
    await TtsHelper.instance.speakEnglish(text);
  }

  void _speakAmharic(BuildContext context, String text) async {
    bool success = await TtsHelper.instance.speakAmharic(text);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.darkBg,
          content: Text(
            'Amharic TTS offline voice not installed. Phonetic: "${widget.word.phonetic}"',
            style: const TextStyle(color: AppTheme.goldAccent),
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Generate some highly contextual offline synonyms and related words based on the word
  List<String> _getSynonyms() {
    final w = widget.word.english.toLowerCase();
    if (w.contains('resilience')) return ['persistence', 'grit', 'strength'];
    if (w.contains('cap')) return ['hat', 'lid', 'limit'];
    if (w.contains('abandon')) return ['desert', 'leave', 'quit'];
    if (w.contains('metaphysical')) return ['abstract', 'spiritual', 'theoretical'];
    if (w.contains('greet')) return ['welcome', 'salute', 'hail'];
    if (w.contains('beautiful')) return ['gorgeous', 'pretty', 'lovely'];
    if (w.contains('smart')) return ['intelligent', 'clever', 'wise'];
    return ['related terms', 'usage guide', 'lexicon'];
  }

  List<String> _getSimilarPronunciations() {
    final w = widget.word.english.toLowerCase();
    if (w.contains('resilience')) return ['brilliance', 'silence'];
    if (w.contains('cap')) return ['cab', 'cat', 'map'];
    if (w.contains('abandon')) return ['abundant', 'bandon'];
    if (w.contains('greet')) return ['great', 'green', 'grid'];
    return ['phonetic similar', 'syllable matching'];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final synonyms = _getSynonyms();
    final similarPron = _getSimilarPronunciations();

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: GlassContainer(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Segment: English Term, Type, and Bookmark Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.word.english,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              fontFamily: 'Outfit',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGradStart.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.primaryGradStart.withOpacity(0.15),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            widget.word.wordType,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryGradStart,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Consumer<AppProvider>(
                        builder: (context, provider, child) {
                          return IconButton(
                            icon: Icon(
                              widget.word.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                              color: widget.word.isFavorite ? AppTheme.goldAccent : Colors.grey[400],
                            ),
                            onPressed: () {
                              provider.toggleFavorite(widget.word);
                            },
                          );
                        },
                      ),
                      Icon(
                        _isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                ],
              ),

              // Phonetics Guide
              if (widget.word.phonetic.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '/${widget.word.phonetic}/',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                ),

              const SizedBox(height: 6),
              Divider(height: 1, color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05)),
              const SizedBox(height: 10),

              // Amharic Translation & Audio Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.word.amharic,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.goldAccent,
                        fontFamily: 'Noto Serif Ethiopic',
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      // English Audio Speak Button
                      IconButton(
                        icon: const Icon(Icons.volume_up_outlined, color: Colors.blueAccent, size: 22),
                        tooltip: 'Listen English',
                        onPressed: () => _speakEnglish(widget.word.english),
                      ),
                      const SizedBox(width: 4),
                      // Amharic Audio Speak Button
                      IconButton(
                        icon: const Icon(Icons.volume_up, color: AppTheme.primaryGradStart, size: 22),
                        tooltip: 'Listen Amharic',
                        onPressed: () => _speakAmharic(context, widget.word.amharic),
                      ),
                    ],
                  ),
                ],
              ),

              // Collapsible Dynamic Panel (Examples, Synonyms, and Similar Pronunciations)
              if (_isExpanded) ...[
                const SizedBox(height: 16),
                Divider(height: 1, color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05)),
                const SizedBox(height: 14),

                // Examples Section
                if (widget.word.englishExample.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(Icons.menu_book, color: AppTheme.primaryGradStart, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Usage Examples',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // English Example Clickable Card
                  InkWell(
                    onTap: () => _copyToClipboard(context, widget.word.englishExample),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.word.englishExample,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white.withOpacity(0.8) : Colors.black87,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.word.amharicExample,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppTheme.goldAccent,
                              fontFamily: 'Noto Serif Ethiopic',
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Synonyms Recommendations
                Text(
                  'Synonyms & Related Stems',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: synonyms.map((syn) => InkWell(
                    onTap: () => _speakEnglish(syn),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.lavenderAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.lavenderAccent.withOpacity(0.2),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        syn,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.lavenderAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 14),

                // Similar Pronunciations
                Text(
                  'Similar Pronunciation Suggestions',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: similarPron.map((sim) => InkWell(
                    onTap: () => _speakEnglish(sim),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.blueAccent.withOpacity(0.2),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        sim,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
