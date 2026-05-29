import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  // Method to launch external links in the web browser safely
  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open link: $urlString'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening link: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Circles for Visual Interest
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradStart.withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryGradEnd.withOpacity(0.12),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // Sleek Custom Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.primaryGradStart, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'About App',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3D Translucent Floating Holographic Sphere (Logo Concept 3)
                  Hero(
                    tag: 'about_logo',
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? Colors.white24 : Colors.black12,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGradEnd.withOpacity(0.25),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(70),
                        child: Image.asset(
                          'assets/images/logo_concept_three.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // App Title & Version
                  const Text(
                    'FidelTranslate',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Text(
                    'Version 1.0.0 (Premium Offline Build)',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // App description Frosted Card
                  GlassContainer(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Offline Intelligent Helper',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGradStart,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'FidelTranslate is a feature-rich, high-performance offline mobile suite designed to bridge language gaps between English and Amharic. Powered by efficient local database compilation and morphological analysis, it delivers translations, pronunciation guides, lexical category definitions, and systematic grammar lessons without needing an internet connection.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),

                  // Developer Profile Frosted Card
                  GlassContainer(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Developer Avatar icon
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryGradStart.withOpacity(0.12),
                          ),
                          child: const Icon(
                            Icons.code_rounded,
                            color: AppTheme.primaryGradStart,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Lead Developer',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Mulugeta Hailu',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Divider(color: isDark ? Colors.white10 : Colors.black12),
                        const SizedBox(height: 12),
                        
                        // Developer Portfolio Clickable Link
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.language_rounded, color: AppTheme.goldAccent),
                          title: const Text('Digital Portfolio'),
                          subtitle: const Text(
                            'mulugetahailu.vercel.app',
                            style: TextStyle(
                              color: AppTheme.primaryGradStart,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: Colors.grey),
                          onTap: () => _launchUrl(context, 'https://mulugetahailu.vercel.app'),
                        ),
                        
                        // Developer Telegram Clickable Handle
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.telegram_rounded, color: Colors.blueAccent),
                          title: const Text('Telegram Contact'),
                          subtitle: const Text(
                            '@mulugetahailu1',
                            style: TextStyle(
                              color: AppTheme.primaryGradStart,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: Colors.grey),
                          onTap: () => _launchUrl(context, 'https://t.me/mulugetahailu1'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
