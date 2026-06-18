import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/platform_card.dart';

class SocialAccountsPage extends StatelessWidget {
  const SocialAccountsPage({Key? key}) : super(key: key);

  void _connectPlatform(BuildContext context, String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Connecting to $platform...'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.indigo.shade600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Row(
        children: [
          if (isDesktop) const Sidebar(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                const CustomAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Connect your channels',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Link your social media accounts to start publishing, analyzing, and engaging.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Wrap(
                          spacing: 24,
                          runSpacing: 24,
                          children: [
                            PlatformCard(
                              name: 'Facebook Page',
                              description: 'Publish and analyze your posts.',
                              icon: Icons.facebook,
                              brandColor: const Color(0xFF1877F2),
                              onConnect: () => _connectPlatform(context, 'Facebook Page'),
                            ),
                            PlatformCard(
                              name: 'Instagram Business',
                              description: 'Schedule photos, videos and reels.',
                              icon: Icons.camera_alt, 
                              brandColor: const Color(0xFFE4405F),
                              onConnect: () => _connectPlatform(context, 'Instagram Business'),
                            ),
                            PlatformCard(
                              name: 'X (Twitter)',
                              description: 'Schedule threads and tweets.',
                              icon: Icons.alternate_email,
                              brandColor: const Color(0xFF000000),
                              onConnect: () => _connectPlatform(context, 'X (Twitter)'),
                            ),
                            PlatformCard(
                              name: 'LinkedIn Page',
                              description: 'Build your professional brand.',
                              icon: Icons.work,
                              brandColor: const Color(0xFF0A66C2),
                              onConnect: () => _connectPlatform(context, 'LinkedIn Page'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
