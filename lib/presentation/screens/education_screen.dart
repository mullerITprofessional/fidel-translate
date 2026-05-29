import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../core/theme.dart';
import '../../core/tts_helper.dart';
import '../../data/models/word_model.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Learning Academy',
            style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppTheme.primaryGradStart,
            labelColor: AppTheme.primaryGradStart,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.stars_rounded), text: 'Academy'),
              Tab(icon: Icon(Icons.record_voice_over_rounded), text: 'Pronounce'),
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'Tenses'),
              Tab(icon: Icon(Icons.style_rounded), text: 'Flashcards'),
              Tab(icon: Icon(Icons.quiz_rounded), text: 'Quiz'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AcademyHomeTab(),
            PronunciationLabTab(),
            TensesAcademyTab(),
            FlashcardsTab(),
            QuizzesTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// 1. ACADEMY HOME TAB (XP Progression & Badges Gallery)
// ---------------------------------------------------------------------
class AcademyHomeTab extends StatelessWidget {
  const AcademyHomeTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;
    final xp = provider.xpPoints;
    final level = (xp ~/ 100) + 1;
    final currentLevelXp = xp % 100;
    final progress = currentLevelXp / 100.0;

    // Badges definitions
    final allBadges = [
      {'name': 'Word Master 🏆', 'desc': 'Unlock standard dictionary vocabulary list'},
      {'name': 'Fast Learner ⚡', 'desc': 'Complete first category or search query'},
      {'name': 'Perfect Score 🏆', 'desc': 'Get 5/5 on a dictionary vocabulary quiz'},
      {'name': 'Daily Legend 🔥', 'desc': 'Reach 8+ days daily streak milestone'},
      {'name': 'Polyglot 🌟', 'desc': 'Bookmark 5 or more vocabulary terms'},
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // XP Progress Radial Card
          GlassContainer(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 110,
                      height: 110,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        backgroundColor: isDark ? Colors.white12 : Colors.black12,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGradStart),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          'Lvl $level',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit',
                          ),
                        ),
                        Text(
                          '$currentLevelXp / 100 XP',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Total Points: $xp XP',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Earn points by bookmariking, flipping flashcards, and taking quizzes!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : Colors.black45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Badges Gallery Title
          const Row(
            children: [
              Icon(Icons.military_tech, color: AppTheme.goldAccent),
              SizedBox(width: 8),
              Text(
                'Achievement Badges',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // List of Badges (unlocked vs locked)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allBadges.length,
            itemBuilder: (context, index) {
              final badge = allBadges[index];
              final isUnlocked = provider.unlockedBadges.contains(badge['name']);

              return GlassContainer(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                gradientColors: isUnlocked
                    ? null
                    : [
                        isDark ? Colors.white.withOpacity(0.01) : Colors.black.withOpacity(0.01),
                        isDark ? Colors.white.withOpacity(0.01) : Colors.black.withOpacity(0.01),
                      ],
                child: Row(
                  children: [
                    // Badge icon circle
                    Opacity(
                      opacity: isUnlocked ? 1.0 : 0.28,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isUnlocked ? AppTheme.goldAccent.withOpacity(0.12) : Colors.grey,
                        ),
                        child: const Icon(Icons.workspace_premium, color: AppTheme.goldAccent, size: 28),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            badge['name']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isUnlocked
                                  ? (isDark ? Colors.white : Colors.black87)
                                  : Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            badge['desc']!,
                            style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : Colors.black45),
                          ),
                        ],
                      ),
                    ),
                    if (isUnlocked)
                      const Icon(Icons.check_circle_rounded, color: AppTheme.greenAccent, size: 20)
                    else
                      const Icon(Icons.lock_outline_rounded, color: Colors.grey, size: 20),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// 2. PRONUNCIATION LAB TAB
// ---------------------------------------------------------------------
class PronunciationLabTab extends StatefulWidget {
  const PronunciationLabTab({Key? key}) : super(key: key);

  @override
  State<PronunciationLabTab> createState() => _PronunciationLabTabState();
}

class _PronunciationLabTabState extends State<PronunciationLabTab> with SingleTickerProviderStateMixin {
  bool _isSlow = TtsHelper.instance.isSlowMode;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _speak(String word) {
    TtsHelper.instance.speakEnglish(word);
    _waveController.forward(from: 0.0);
  }

  void _toggleSlow(bool val) async {
    await TtsHelper.instance.setSlowMode(val);
    setState(() {
      _isSlow = val;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    final List<PronounceRule> rules = [
      PronounceRule(
        titleEn: 'The Silent "E" Rule',
        titleAm: 'የማይነበበው "E" ሕግ',
        descEn: 'When a short word ends with a consonant followed by "E", the E is silent but lengthens the previous vowel sound.',
        descAm: 'አንድ አጭር ቃል በተነባቢ እና በ "E" ሲያልቅ፣ E አይነበብም፤ ነገር ግን ከእሱ በፊት ያለውን አናባቢ ድምፅ ያስረዝመዋል።',
        icon: Icons.star_border,
        wordPairs: [
          PronounceWordPair(
            leftWord: 'Cap', leftPhonetic: 'ካፕ', leftMeaning: 'ቆብ (Short A)',
            rightWord: 'Cape', rightPhonetic: 'ኬፕ', rightMeaning: 'ካባ (Long A)',
            amharicNotes: 'የ "A" ድምፅ ከ "አ" ወደ "ኤ" ተቀየረ።'
          ),
          PronounceWordPair(
            leftWord: 'Bit', leftPhonetic: 'ቢት', leftMeaning: 'ትንሽ (Short I)',
            rightWord: 'Bite', rightPhonetic: 'ባይት', rightMeaning: 'መንከስ (Long I)',
            amharicNotes: 'የ "I" ድምፅ ከ "ኢ" ወደ "አይ" ተቀየረ።'
          ),
          PronounceWordPair(
            leftWord: 'Hop', leftPhonetic: 'ሆፕ', leftMeaning: 'መንጠር (Short O)',
            rightWord: 'Hope', rightPhonetic: 'ሆውፕ', rightMeaning: 'ተስፋ (Long O)',
            amharicNotes: 'የ "O" ድምፅ ከ "ኦ" ወደ "ኦው" ተቀየረ።'
          ),
          PronounceWordPair(
            leftWord: 'Tub', leftPhonetic: 'ታብ', leftMeaning: 'ገንዳ (Short U)',
            rightWord: 'Tube', rightPhonetic: 'ትዩብ', rightMeaning: 'ቱቦ (Long U)',
            amharicNotes: 'የ "U" ድምፅ ከ "አ" ወደ "ዩ" ተቀየረ።'
          ),
        ],
      ),
      PronounceRule(
        titleEn: 'Multi-Sound "C" & "G"',
        titleAm: 'የ "C" እና "G" ድርብ ድምፆች',
        descEn: 'The letters C and G are Soft (sound like S and J) before E, I, Y, and Hard (sound like K and G) before A, O, U.',
        descAm: 'C እና G ፊደላት ከ E, I, Y በፊት ሲመጡ የለሰለሰ ድምፅ (እንደ ስ እና ጅ)፣ ከ A, O, U በፊት ደግሞ የጠነከረ ድምፅ (እንደ ክ እና ግ) ይኖራቸዋል።',
        icon: Icons.font_download,
        wordPairs: [],
        categorizedLists: {
          'Soft C (/s/ - ስ)': ['Cent (ሴንት)', 'City (ሲቲ)', 'Cycle (ሳይክል)'],
          'Hard C (/k/ - ክ)': ['Cat (ካት)', 'Cow (ካው)', 'Cup (ካፕ)'],
          'Soft G (/dʒ/ - ጅ)': ['Gem (ጄም - ዕንቁ)', 'Giant (ጃይንት - ግዙፍ)', 'Gym (ጂም)'],
          'Hard G (/g/ - ግ)': ['Game (ጌም - ጨዋታ)', 'Goat (ጎውት - ፍየል)', 'Gum (ጋም - ማስቲካ)'],
        },
      ),
      PronounceRule(
        titleEn: 'L-R Minimal Pairs & Clusters',
        titleAm: 'የ L-R ንፅፅር እና ተከታታይ ተነባቢዎች',
        descEn: 'Amharic speakers must practice distinguishing between L and R and sliding directly into starting S-clusters without adding an "እ" sound.',
        descAm: 'በ L እና R መካከል ያለውን የድምፅ ልዩነት መለማመድ እና በ S በሚጀምሩ ቃላት ላይ "እ" ሳንጨምር በቀጥታ ድምፁን ማስኬድ።',
        icon: Icons.compare_arrows,
        wordPairs: [
          PronounceWordPair(
            leftWord: 'Fly', leftPhonetic: 'ፍላይ', leftMeaning: 'መብረር',
            rightWord: 'Fry', rightPhonetic: 'ፍራይ', rightMeaning: 'መጥበስ',
            amharicNotes: 'በ L እና R መካከል ያለው ልዩነት ቃሉን ሙሉ በሙሉ ይቀይረዋል።'
          ),
          PronounceWordPair(
            leftWord: 'Light', leftPhonetic: 'ላይት', leftMeaning: 'ብርሃን',
            rightWord: 'Right', rightPhonetic: 'ራይት', rightMeaning: 'ትክክል/ቀኝ',
            amharicNotes: 'ምላስን ወደ ላይ በመንካት (L) እና ምላስን ወደ ኋላ በማጠፍ (R) ይለማመዱ።'
          ),
          PronounceWordPair(
            leftWord: 'Glass', leftPhonetic: 'ግላስ', leftMeaning: 'ብርጭቆ',
            rightWord: 'Grass', rightPhonetic: 'ግራስ', rightMeaning: 'ሳር',
            amharicNotes: 'የ L እና R ልዩነት ለትክክለኛ ተግባቦት ወሳኝ ነው።'
          ),
        ],
        categorizedLists: {
          'Starting S Clusters (በቀጥታ በ "ስ" ይጀምሩ - "እስ" አይበሉ)': [
            'School (ስኩል - ትምህርት ቤት)',
            'Stop (ስቶፕ - መቆም)',
            'Speak (ስፒክ - መናገር)',
          ],
        },
      ),
    ];

    return Column(
      children: [
        // Lab Top Configuration bar
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            margin: EdgeInsets.zero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.settings_voice, color: AppTheme.primaryGradStart, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Slow Pronunciation Speed',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: _isSlow,
                  activeColor: AppTheme.primaryGradStart,
                  onChanged: _toggleSlow,
                ),
              ],
            ),
          ),
        ),

        // Waveform simulator visual
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            final double scale = 1.0 + (_waveController.value * 0.15);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(12, (index) {
                  final double randomHeight = 8.0 + (sin(index + _waveController.value * 6) * 16.0).abs();
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 3.5,
                    height: randomHeight * scale,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGradStart.withOpacity(0.45 + (index % 3) * 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            );
          },
        ),

        // Rules List
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(left: 12, right: 12, bottom: 20),
            itemCount: rules.length,
            itemBuilder: (context, index) {
              final rule = rules[index];
              return GlassContainer(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: Icon(rule.icon, color: AppTheme.primaryGradStart),
                  title: Text(
                    rule.titleEn,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.primaryGradStart),
                  ),
                  subtitle: Text(
                    rule.titleAm,
                    style: const TextStyle(fontSize: 11, color: AppTheme.goldAccent, fontFamily: 'Noto Serif Ethiopic'),
                  ),
                  childrenPadding: const EdgeInsets.all(12),
                  shape: const Border(),
                  children: [
                    const Divider(color: Colors.white12),
                    Text(rule.descEn, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
                    const SizedBox(height: 4),
                    Text(rule.descAm, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54, fontFamily: 'Noto Serif Ethiopic')),
                    const SizedBox(height: 12),

                    if (rule.wordPairs.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...rule.wordPairs.map((pair) => Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black26 : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _speak(pair.leftWord),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const Icon(Icons.volume_up, size: 12, color: AppTheme.primaryGradStart),
                                                const SizedBox(width: 4),
                                                Text(pair.leftWord, style: const TextStyle(fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                            Text(pair.leftMeaning, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Text('vs', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGradStart)),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _speak(pair.rightWord),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const Icon(Icons.volume_up, size: 12, color: AppTheme.primaryGradStart),
                                                const SizedBox(width: 4),
                                                Text(pair.rightWord, style: const TextStyle(fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                            Text(pair.rightMeaning, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(pair.amharicNotes, style: const TextStyle(fontSize: 11, color: AppTheme.goldAccent, fontFamily: 'Noto Serif Ethiopic')),
                              ],
                            ),
                          )),
                    ],

                    if (rule.categorizedLists != null) ...[
                      const SizedBox(height: 8),
                      ...rule.categorizedLists!.entries.map((entry) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.key, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryGradStart)),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: entry.value.map((word) {
                                  final rawWord = word.split(' ')[0];
                                  return InkWell(
                                    onTap: () => _speak(rawWord),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.volume_up, size: 11, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(word, style: const TextStyle(fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 8),
                            ],
                          )),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// 3. TENSES HUB TAB (Existing list styled with premium headers)
// ---------------------------------------------------------------------
class TensesAcademyTab extends StatelessWidget {
  const TensesAcademyTab({Key? key}) : super(key: key);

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
      padding: const EdgeInsets.all(12),
      itemCount: tenses.length,
      itemBuilder: (context, index) {
        final tense = tenses[index];
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              tense.tenseName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGradStart,
              ),
            ),
            subtitle: Text(
              'Formula: ${tense.formula}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white30 : Colors.black45,
              ),
            ),
            childrenPadding: const EdgeInsets.all(8),
            shape: const Border(),
            children: [
              const Divider(color: Colors.white12),
              const SizedBox(height: 4),
              Text('English: ${tense.descriptionEn}', style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
              const SizedBox(height: 2),
              Text('አማርኛ: ${tense.descriptionAm}', style: const TextStyle(fontSize: 13, fontFamily: 'Noto Serif Ethiopic', color: AppTheme.goldAccent)),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Practice Examples:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
              const SizedBox(height: 6),
              ...tense.examples.map((ex) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.grey[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.volume_up, color: AppTheme.primaryGradStart, size: 18),
                          onPressed: () => TtsHelper.instance.speakEnglish(ex.english),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ex.english, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(ex.amharic, style: const TextStyle(fontFamily: 'Noto Serif Ethiopic', color: AppTheme.goldAccent, fontSize: 13)),
                            ],
                          ),
                        ),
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

// ---------------------------------------------------------------------
// 4. FLASHCARDS TAB (Spaced-Repetition Interactive Flip Deck)
// ---------------------------------------------------------------------
class FlashcardsTab extends StatefulWidget {
  const FlashcardsTab({Key? key}) : super(key: key);

  @override
  State<FlashcardsTab> createState() => _FlashcardsTabState();
}

class _FlashcardsTabState extends State<FlashcardsTab> {
  int _cardIndex = 0;
  bool _isFlipped = false;

  void _flipCard() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _nextCard(AppProvider provider) {
    setState(() {
      _isFlipped = false;
      if (provider.allWords.isNotEmpty) {
        _cardIndex = (_cardIndex + 1) % provider.allWords.length;
      }
    });
  }

  void _markMastered(AppProvider provider) {
    provider.addXp(5);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Flashcard Mastered! +5 XP earned ✨'),
        duration: Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.greenAccent,
      ),
    );
    _nextCard(provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    if (provider.allWords.isEmpty) {
      return const Center(child: Text('Add standard vocabulary to practice flashcards!'));
    }

    final currentWord = provider.allWords[_cardIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Tap Flashcard to Flip',
            style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Flippable Container card
          GestureDetector(
            onTap: _flipCard,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _isFlipped ? AppTheme.goldAccent.withOpacity(0.3) : AppTheme.primaryGradStart.withOpacity(0.3),
                  width: 2.0,
                ),
                gradient: LinearGradient(
                  colors: _isFlipped
                      ? [AppTheme.darkCard.withOpacity(0.9), AppTheme.darkCard.withOpacity(0.7)]
                      : [AppTheme.primaryGradStart.withOpacity(0.08), AppTheme.primaryGradEnd.withOpacity(0.12)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _isFlipped ? AppTheme.goldAccent.withOpacity(0.1) : AppTheme.primaryGradStart.withOpacity(0.1),
                    blurRadius: 16,
                  )
                ],
              ),
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isFlipped ? 'AMHARIC TRANSLATION' : 'ENGLISH TERM',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _isFlipped ? AppTheme.goldAccent : AppTheme.primaryGradStart,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _isFlipped ? currentWord.amharic : currentWord.english,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        fontFamily: _isFlipped ? 'Noto Serif Ethiopic' : 'Outfit',
                        color: _isFlipped ? AppTheme.goldAccent : (isDark ? Colors.white : Colors.black87),
                      ),
                    ),
                    if (!_isFlipped && currentWord.phonetic.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '/${currentWord.phonetic}/',
                        style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    ],
                    if (_isFlipped && currentWord.englishExample.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        currentWord.englishExample,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  side: const BorderSide(color: AppTheme.primaryGradStart),
                ),
                onPressed: () => _nextCard(provider),
                icon: const Icon(Icons.skip_next, color: AppTheme.primaryGradStart),
                label: const Text('Skip Card', style: TextStyle(color: AppTheme.primaryGradStart)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGradStart,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () => _markMastered(provider),
                icon: const Icon(Icons.done_all, color: Colors.white),
                label: const Text('Mastered (+5 XP)', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// 5. QUIZZES TAB (Interactive Vocabulary Quiz)
// ---------------------------------------------------------------------
class QuizzesTab extends StatefulWidget {
  const QuizzesTab({Key? key}) : super(key: key);

  @override
  State<QuizzesTab> createState() => _QuizzesTabState();
}

class _QuizzesTabState extends State<QuizzesTab> {
  bool _quizActive = false;
  int _currentQuestionIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  bool _isAnswered = false;

  List<QuizQuestion> _questions = [];

  void _generateQuiz(List<WordModel> words) {
    if (words.length < 5) return;
    
    final random = Random();
    final List<WordModel> shuffledWords = List.from(words)..shuffle(random);
    final quizWords = shuffledWords.sublist(0, min(5, shuffledWords.length));

    final List<QuizQuestion> newQuestions = [];
    for (var targetWord in quizWords) {
      final List<String> options = [targetWord.amharic];
      
      // Select 3 incorrect random options
      final incorrectCandidates = words.where((w) => w.id != targetWord.id).toList()..shuffle(random);
      for (int i = 0; i < min(3, incorrectCandidates.length); i++) {
        options.add(incorrectCandidates[i].amharic);
      }
      
      // Shuffle options list
      options.shuffle(random);

      newQuestions.add(QuizQuestion(
        englishWord: targetWord.english,
        correctAnswer: targetWord.amharic,
        options: options,
      ));
    }

    setState(() {
      _questions = newQuestions;
      _currentQuestionIndex = 0;
      _score = 0;
      _selectedOptionIndex = null;
      _isAnswered = false;
      _quizActive = true;
    });
  }

  void _submitAnswer(int optionIndex) {
    if (_isAnswered) return;

    final question = _questions[_currentQuestionIndex];
    final isCorrect = question.options[optionIndex] == question.correctAnswer;

    setState(() {
      _selectedOptionIndex = optionIndex;
      _isAnswered = true;
      if (isCorrect) {
        _score++;
      }
    });
  }

  void _nextQuestion(AppProvider provider) {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
        _isAnswered = false;
      });
    } else {
      // Quiz Finished
      setState(() {
        _quizActive = false;
      });
      
      // Add XP & check badge eligibility
      final gainedXp = _score * 10;
      provider.addXp(gainedXp);
      
      if (_score == 5) {
        provider.unlockBadge('Perfect Score 🏆');
        provider.addXp(50); // Bonus XP
        _showSuccessDialog("Perfect Score!", "Awesome! You scored 5/5. You unlocked the Perfect Score 🏆 badge and earned 100 total XP!");
      } else {
        _showSuccessDialog("Quiz Completed!", "You scored $_score/5. Keep practicing to unlock the gold achievement badge! Gained $gainedXp XP.");
      }
    }
  }

  void _showSuccessDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Awesome'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    if (provider.allWords.length < 5) {
      return const Center(child: Text('Requires at least 5 dictionary words to play Quizzes!'));
    }

    if (!_quizActive) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryGradStart.withOpacity(0.12),
                ),
                child: const Icon(Icons.quiz_outlined, size: 64, color: AppTheme.primaryGradStart),
              ),
              const SizedBox(height: 24),
              const Text(
                'Vocabulary Mastery Quiz',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Test your skills with 5 interactive dictionary translation questions offline!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGradStart,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => _generateQuiz(provider.allWords),
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                label: const Text('Start Quiz', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Progress bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1} of 5',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGradStart),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / 5.0,
              backgroundColor: isDark ? Colors.white12 : Colors.black12,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGradStart),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 32),

          // Question Prompt card
          GlassContainer(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Column(
              children: [
                const Text(
                  'What is the Amharic translation for:',
                  style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  question.englishWord,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Options List
          ...List.generate(question.options.length, (index) {
            final option = question.options[index];
            final isCorrectOption = option == question.correctAnswer;
            final isSelected = _selectedOptionIndex == index;

            Color tileColor = isDark ? Colors.white.withOpacity(0.04) : Colors.grey[100]!;
            Color borderColor = Colors.transparent;

            if (_isAnswered) {
              if (isCorrectOption) {
                borderColor = AppTheme.greenAccent.withOpacity(0.6);
                tileColor = AppTheme.greenAccent.withOpacity(0.08);
              } else if (isSelected) {
                borderColor = Colors.redAccent.withOpacity(0.6);
                tileColor = Colors.redAccent.withOpacity(0.08);
              }
            } else if (isSelected) {
              borderColor = AppTheme.primaryGradStart;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor, width: 2.0),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: tileColor,
                title: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Noto Serif Ethiopic',
                  ),
                ),
                trailing: _isAnswered
                    ? (isCorrectOption
                        ? const Icon(Icons.check_circle_rounded, color: AppTheme.greenAccent)
                        : (isSelected
                            ? const Icon(Icons.cancel_rounded, color: Colors.redAccent)
                            : null))
                    : null,
                onTap: () => _submitAnswer(index),
              ),
            );
          }),
          const Spacer(),

          // Confirm Next Question button
          if (_isAnswered)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGradStart,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => _nextQuestion(provider),
              child: Text(
                _currentQuestionIndex == 4 ? 'Finish Quiz' : 'Next Question',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }
}

// Support structures for lab tab & questions
class QuizQuestion {
  final String englishWord;
  final String correctAnswer;
  final List<String> options;

  QuizQuestion({
    required this.englishWord,
    required this.correctAnswer,
    required this.options,
  });
}

class PronounceRule {
  final String titleEn;
  final String titleAm;
  final String descEn;
  final String descAm;
  final IconData icon;
  final List<PronounceWordPair> wordPairs;
  final Map<String, List<String>>? categorizedLists;

  PronounceRule({
    required this.titleEn,
    required this.titleAm,
    required this.descEn,
    required this.descAm,
    required this.icon,
    required this.wordPairs,
    this.categorizedLists,
  });
}

class PronounceWordPair {
  final String leftWord;
  final String leftPhonetic;
  final String leftMeaning;
  final String rightWord;
  final String rightPhonetic;
  final String rightMeaning;
  final String amharicNotes;

  PronounceWordPair({
    required this.leftWord,
    required this.leftPhonetic,
    required this.leftMeaning,
    required this.rightWord,
    required this.rightPhonetic,
    required this.rightMeaning,
    required this.amharicNotes,
  });
}
