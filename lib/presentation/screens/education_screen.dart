import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/tts_helper.dart';
import '../../data/models/tense_model.dart';
import '../../data/models/grammar_model.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Education Hub'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryGradStart,
            labelColor: AppTheme.primaryGradStart,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.av_timer), text: 'Tenses (ጊዜያት)'),
              Tab(icon: Icon(Icons.menu_book), text: 'Grammar (ሰዋስው)'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TensesTab(),
            GrammarTab(),
          ],
        ),
      ),
    );
  }
}

class TensesTab extends StatelessWidget {
  const TensesTab({Key? key}) : super(key: key);

  void _speakEnglish(String text) async {
    await TtsHelper.instance.speakEnglish(text);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final tenses = provider.tenses;
    final isDark = provider.isDarkMode;

    if (tenses.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: tenses.length,
      itemBuilder: (context, index) {
        final tense = tenses[index];
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(
              tense.tenseName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGradStart,
              ),
            ),
            subtitle: Text(
              'Formula: ${tense.formula}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white38 : Colors.black45,
              ),
            ),
            childrenPadding: const EdgeInsets.all(8),
            shape: const Border(), // Removes bottom border line of expansion tile
            children: [
              const Divider(color: Color(0xFF2E2F3E)),
              const SizedBox(height: 8),
              
              // Descriptions
              Text(
                'English: ${tense.descriptionEn}',
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                'አማርኛ: ${tense.descriptionAm}',
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Noto Serif Ethiopic',
                  color: AppTheme.goldAccent,
                ),
              ),
              
              const SizedBox(height: 16),
              const Text(
                'Conjugation Examples:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              
              // Examples list
              ...tense.examples.map((ex) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                ex.english,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up, size: 18, color: AppTheme.primaryGradStart),
                              onPressed: () => _speakEnglish(ex.english),
                            ),
                          ],
                        ),
                        Text(
                          ex.amharic,
                          style: const TextStyle(
                            fontFamily: 'Noto Serif Ethiopic',
                            color: AppTheme.goldAccent,
                            fontSize: 15,
                          ),
                        ),
                        if (ex.explanation.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            ex.explanation,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white30 : Colors.black38,
                              style: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }
}

class GrammarTab extends StatelessWidget {
  const GrammarTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final lessons = provider.grammarLessons;
    final isDark = provider.isDarkMode;

    if (lessons.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(
              lesson.titleEn,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGradStart,
              ),
            ),
            subtitle: Text(
              lesson.titleAm,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Noto Serif Ethiopic',
                color: AppTheme.goldAccent,
              ),
            ),
            childrenPadding: const EdgeInsets.all(8),
            shape: const Border(),
            children: [
              const Divider(color: Color(0xFF2E2F3E)),
              const SizedBox(height: 8),
              
              // Content details
              Text(
                lesson.contentEn,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                lesson.contentAm,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  fontFamily: 'Noto Serif Ethiopic',
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              
              const SizedBox(height: 16),
              const Text(
                'Comparison Details:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              
              // Examples
              ...lesson.examples.map((ex) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'English: ${ex.english}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'አማርኛ: ${ex.amharic}',
                          style: const TextStyle(
                            fontFamily: 'Noto Serif Ethiopic',
                            color: AppTheme.goldAccent,
                          ),
                        ),
                        if (ex.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Notes: ${ex.notes}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white30 : Colors.black38,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }
}
