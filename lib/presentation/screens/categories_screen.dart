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
                        color: isDark ? Colors.white55 : Colors.black54,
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
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(icon, color: color, size: 32),
                                  ),
                                  const Spacer(),
                                  Text(
                                    category.nameEn,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    category.nameAm,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'Noto Serif Ethiopic',
                                      color: isDark ? Colors.white55 : Colors.black54,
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
