import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/tts_helper.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/word_card.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({Key? key}) : super(key: key);

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _speakText(BuildContext context, String text, bool isEnglish) async {
    if (text.isEmpty) return;
    if (isEnglish) {
      await TtsHelper.instance.speakEnglish(text);
    } else {
      bool success = await TtsHelper.instance.speakAmharic(text);
      if (!success && context.mounted) {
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
        content: Text('Copied translation to clipboard'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isEnToAm = provider.isEnglishToAmharic;
    final isDark = provider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilingual Translator'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Language Toggle Banner
              GlassContainer(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      isEnToAm ? 'English' : 'አማርኛ (Amharic)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.swap_horiz,
                        color: AppTheme.primaryGradStart,
                        size: 28,
                      ),
                      onPressed: () {
                        provider.toggleLanguageDirection();
                        _inputController.clear();
                      },
                    ),
                    Text(
                      isEnToAm ? 'አማርኛ (Amharic)' : 'English',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),

              // 2. Input Box Card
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
                            fontSize: 12,
                            color: isDark ? Colors.white38 : Colors.black45,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_inputController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _inputController.clear();
                              provider.clearTranslation();
                            },
                          ),
                      ],
                    ),
                    TextField(
                      controller: _inputController,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 18),
                      textInputAction: TextInputAction.translate,
                      onChanged: (val) {
                        provider.translate(val);
                      },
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
                          icon: const Icon(Icons.volume_up, color: Colors.grey),
                          onPressed: () => _speakText(
                            context,
                            _inputController.text,
                            isEnToAm,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 3. Output Box Card
              if (provider.translationOutput.isNotEmpty)
                GlassContainer(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  gradientColors: isDark 
                      ? [
                          AppTheme.primaryGradStart.withOpacity(0.1),
                          AppTheme.primaryGradEnd.withOpacity(0.15),
                        ]
                      : [
                          AppTheme.primaryGradStart.withOpacity(0.05),
                          AppTheme.primaryGradEnd.withOpacity(0.05),
                        ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEnToAm ? 'Amharic Translation' : 'English Translation',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white38 : Colors.black45,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        provider.translationOutput,
                        style: TextStyle(
                          fontSize: 22,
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
                            icon: const Icon(Icons.copy, color: AppTheme.primaryGradStart),
                            onPressed: () => _copyToClipboard(context, provider.translationOutput),
                          ),
                          IconButton(
                            icon: const Icon(Icons.volume_up, color: AppTheme.primaryGradEnd),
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

              // 4. Breakdown & Segmentation Section
              if (provider.translationSegments.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.layers, color: AppTheme.goldAccent, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Word-by-Word Breakdown',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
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
        ),
      ),
    );
  }
}
