import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/tts_helper.dart';
import '../../core/theme.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import 'glass_container.dart';

class WordCard extends StatelessWidget {
  final WordModel word;

  const WordCard({
    Key? key,
    required this.word,
  }) : super(key: key);

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: "$text" to clipboard'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _speakEnglish(String text) async {
    await TtsHelper.instance.speakEnglish(text);
  }

  void _speakAmharic(BuildContext context, String text) async {
    bool success = await TtsHelper.instance.speakAmharic(text);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.darkBg,
          content: Text(
            'Amharic TTS not found. Please download "Amharic language pack" in Google Speech Services settings. Phonetic: "${word.phonetic}"',
            style: const TextStyle(color: Colors.amberAccent),
          ),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GlassContainer(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: English, Word Type & Favorite Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    word.english,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, py: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGradStart.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      word.wordType,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryGradStart,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Consumer<AppProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    icon: Icon(
                      word.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                      color: word.isFavorite ? AppTheme.goldAccent : Colors.grey,
                    ),
                    onPressed: () {
                      provider.toggleFavorite(word);
                    },
                  );
                },
              ),
            ],
          ),
          
          // Phonetic Transliteration
          if (word.phonetic.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '/${word.phonetic}/',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
          
          const Divider(height: 20, color: Color(0xFF2E2F3E)),
          
          // Amharic Translation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  word.amharic,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.goldAccent,
                    fontFamily: 'Noto Serif Ethiopic',
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: AppTheme.primaryGradStart),
                    tooltip: 'Pronounce Amharic',
                    onPressed: () => _speakAmharic(context, word.amharic),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_outlined, color: Colors.blueAccent),
                    tooltip: 'Pronounce English',
                    onPressed: () => _speakEnglish(word.english),
                  ),
                ],
              )
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Example Sentences
          if (word.englishExample.isNotEmpty) ...[
            Text(
              'Example Usage:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white38 : Colors.black45,
              ),
            ),
            const SizedBox(height: 4),
            // English Example
            GestureDetector(
              onTap: () => _copyToClipboard(context, word.englishExample),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppTheme.primaryGradStart)),
                  Expanded(
                    child: Text(
                      word.englishExample,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Amharic Example
            GestureDetector(
              onTap: () => _copyToClipboard(context, word.amharicExample),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppTheme.goldAccent)),
                  Expanded(
                    child: Text(
                      word.amharicExample,
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontFamily: 'Noto Serif Ethiopic',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
