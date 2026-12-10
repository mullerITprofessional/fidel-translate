import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import 'category_detail_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'emoji_emotions':
        return Icons.emoji_emotions_rounded;
      case 'business_center':
        return Icons.business_center_rounded;
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'shopping_cart':
        return Icons.shopping_cart_rounded;
      case 'explore':
        return Icons.explore_rounded;
      case 'checkroom':
        return Icons.checkroom_rounded;
      case 'favorite_border':
        return Icons.favorite_border_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      case 'monetization_on':
        return Icons.monetization_on_rounded;
      case 'chat':
        return Icons.chat_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'computer':
        return Icons.computer_rounded;
      case 'fitness_center':
        return Icons.fitness_center_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'wb_sunny':
        return Icons.wb_sunny_rounded;
      case 'pets':
        return Icons.pets_rounded;
      case 'church':
        return Icons.church_rounded;
      case 'gavel':
        return Icons.gavel_rounded;
      case 'warning':
        return Icons.warning_rounded;
      case 'child_care':
        return Icons.child_care_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'today':
        return Icons.today_rounded;
      case 'music_note':
        return Icons.music_note_rounded;
      case 'brush':
        return Icons.brush_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'forum':
        return Icons.forum_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'celebration':
        return Icons.celebration_rounded;
      case 'flight_takeoff':
        return Icons.flight_takeoff_rounded;
      case 'phone_android':
        return Icons.phone_android_rounded;
      case 'leaderboard':
        return Icons.leaderboard_rounded;
      case 'account_balance':
        return Icons.account_balance_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'people':
        return Icons.people_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  Color _getCategoryColor(int id) {
    switch (id) {
      case 1:
        return const Color(0xFFF43F5E); // Rose
      case 2:
        return const Color(0xFF3B82F6); // Blue
      case 3:
        return const Color(0xFF10B981); // Emerald
      case 4:
        return const Color(0xFFF59E0B); // Amber
      case 5:
        return const Color(0xFF8B5CF6); // Purple
      case 6:
        return const Color(0xFF06B6D4); // Cyan
      case 7:
        return const Color(0xFFEC4899); // Pink
      case 8:
        return const Color(0xFFE11D48); // Red
      case 9:
        return const Color(0xFFEF4444); // Red/Love
      case 10:
        return const Color(0xFF10B981); // Emerald/Finance
      case 11:
        return const Color(0xFF6366F1); // Indigo/Conversation
      case 12:
        return const Color(0xFFD97706); // Dark Amber/Education
      case 13:
        return const Color(0xFF8B5CF6); // Violet/Tech
      case 14:
        return const Color(0xFF10B981); // Emerald/Fitness
      case 15:
        return const Color(0xFF06B6D4); // Cyan/Home
      case 16:
        return const Color(0xFFF59E0B); // Amber/Weather
      case 17:
        return const Color(0xFF10B981); // Green/Animals
      case 18:
        return const Color(0xFF8B5CF6); // Purple/Religion
      case 19:
        return const Color(0xFF3B82F6); // Blue/Government
      case 20:
        return const Color(0xFFEF4444); // Red/Safety
      case 21:
        return const Color(0xFF06B6D4); // Cyan/Kids
      case 22:
        return const Color(0xFFEC4899); // Pink/Colors & Numbers
      case 23:
        return const Color(0xFF10B981); // Emerald/Time
      case 24:
        return const Color(0xFFF43F5E); // Rose/Music
      case 25:
        return const Color(0xFF8B5CF6); // Purple/Art
      case 26:
        return const Color(0xFF3B82F6); // Blue/Science
      case 27:
        return const Color(0xFFF59E0B); // Amber/Jobs
      case 28:
        return const Color(0xFF06B6D4); // Cyan/Communication
      case 29:
        return const Color(0xFFE11D48); // Red/Idioms
      case 30:
        return const Color(0xFFEC4899); // Pink/Holidays
      case 31:
        return const Color(0xFF6366F1); // Indigo/Airport
      case 32:
        return const Color(0xFF3B82F6); // Blue/Mobile Phones
      case 33:
        return const Color(0xFFF59E0B); // Amber/Motivation & Leadership
      case 34:
        return const Color(0xFF10B981); // Emerald/Banking & Finance
      case 35:
        return const Color(0xFFEC4899); // Pink/Ethiopian Traditional Foods
      case 36:
        return const Color(0xFF8B5CF6); // Purple/Ethiopian Culture
      default:
        return AppTheme.primaryGradStart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final categories = provider.categories;
    final isDark = provider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Categories'),
      ),
      body: SafeArea(
        child: categories.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learn Vocabulary by Topic',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select a domain to browse words, meanings, examples, and practice offline pronunciation.',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.95,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final color = _getCategoryColor(category.id);
                          final icon = _getIconData(category.iconName);

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CategoryDetailScreen(category: category),
                                ),
                              );
                            },
                            child: GlassContainer(
                              margin: EdgeInsets.zero,
                              padding: EdgeInsets.zero,
                              gradientColors: isDark
                                  ? [
                                      color.withOpacity(0.24),
                                      const Color(0xFF1E243E).withOpacity(0.92),
                                    ]
                                  : [
                                      color.withOpacity(0.12),
                                      Colors.white.withOpacity(0.9),
                                    ],
                              border: Border.all(
                                color: color.withOpacity(isDark ? 0.30 : 0.25),
                                width: 1.2,
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    right: -14,
                                    bottom: -14,
                                    child: Icon(
                                      icon,
                                      size: 92,
                                      color: color.withOpacity(0.08),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    color.withOpacity(0.28),
                                                    color.withOpacity(0.12),
                                                  ],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(color: color.withOpacity(0.35)),
                                              ),
                                              child: Icon(icon, color: color, size: 26),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 14,
                                                color: color,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Spacer(),
                                        Text(
                                          category.nameEn,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: isDark ? Colors.white : Colors.black87,
                                            height: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          category.nameAm,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Noto Serif Ethiopic',
                                            color: color.withOpacity(0.95),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
