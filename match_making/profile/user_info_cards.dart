// lib/main.dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// EXAMPLE: 20 dummy profiles
final List<Profile> demoProfiles = List.generate(
  42,
  (index) => Profile(
    name: 'Anjali Menon #${index + 1}',
    title: 'Software Engineer & Kathakali Enthusiast',
    tagline: 'My Path, My Partner',
    photoUrl:
        'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg',
    tags: ['Tech Innovator', 'Cultural Roots', 'Strong Values'],
    about:
        'About building platforms by day, exploring art by night. I\'m looking for someone who appreciates both ambition and tradition.',
    lookingFor: ['Ambitious Partner', 'Cultural Connection', 'Sense of Humor'],
    interests: ['Carnatic Music', 'Travel', 'Tradition & English'],
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile Card Demo',
      debugShowCheckedModeBanner: false,
      home: const ProfileScreen(),
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF24B36B)),
        useMaterial3: true,
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      body: LayoutBuilder(
        builder: (context, constraints) {
          double cardWidth;
          if (constraints.maxWidth >= 1200) {
            cardWidth = 420;
          } else if (constraints.maxWidth >= 800) {
            cardWidth = 360;
          } else {
            cardWidth = constraints.maxWidth * 0.9;
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: demoProfiles
                    .map(
                      (p) => SizedBox(
                        width: cardWidth,
                        child: ProfileCard(profile: p),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// MODEL
class Profile {
  final String name;
  final String title;
  final String tagline;
  final String photoUrl;
  final List<String> tags;
  final String about;
  final List<String> lookingFor;
  final List<String> interests;

  Profile({
    required this.name,
    required this.title,
    required this.tagline,
    required this.photoUrl,
    required this.tags,
    required this.about,
    required this.lookingFor,
    required this.interests,
  });
}

/// CARD UI
class ProfileCard extends StatelessWidget {
  final Profile profile;

  const ProfileCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // COMPACT MODE for mobile-width cards
        final bool isCompact = c.maxWidth < 380;

        final double cardPadding = isCompact ? 16 : 24;
        final double avatarRadius = isCompact ? 30 : 44;
        final double nameSize = isCompact ? 18 : 20;
        final double titleSize = isCompact ? 11 : 13;
        final double taglineSize = isCompact ? 14 : 16;
        final double bodySize = isCompact ? 12 : 13;
        final double chipFont = isCompact ? 11 : 12;
        final double sectionSpacing = isCompact ? 10 : 14;
        final double buttonSize = isCompact ? 44 : 56;
        final double buttonIcon = isCompact ? 22 : 26;

        final theme = Theme.of(context);

        return Container(
          padding:
              EdgeInsets.symmetric(horizontal: cardPadding, vertical: cardPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                blurRadius: 18,
                offset: const Offset(0, 12),
                color: Colors.black.withOpacity(0.06),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ProfileHeader(
                profile: profile,
                avatarRadius: avatarRadius,
                nameSize: nameSize,
                titleSize: titleSize,
              ),
              SizedBox(height: sectionSpacing),

              // tagline
              Text(
                profile.tagline,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: taglineSize,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: sectionSpacing * 0.7),

              // dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  final isActive = index == 1;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: isActive ? 7 : 5,
                    height: isActive ? 7 : 5,
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF24B36B)
                          : Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),

              SizedBox(height: sectionSpacing),

              // tags
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: profile.tags
                    .map(
                      (t) => Chip(
                        label: Text(
                          t,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: chipFont,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: const Color(0xFF3B3F4C),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    )
                    .toList(),
              ),

              SizedBox(height: sectionSpacing),

              // about
              Text(
                profile.about,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: bodySize,
                  color: Colors.grey.shade700,
                  height: 1.35,
                ),
                textAlign: TextAlign.left,
              ),

              SizedBox(height: sectionSpacing),

              // Looking For / Interests
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _BulletSection(
                      title: 'Looking For',
                      items: profile.lookingFor,
                      icon: Icons.check_circle,
                      iconColor: const Color(0xFF24B36B),
                      bodySize: bodySize,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BulletSection(
                      title: 'Interests',
                      items: profile.interests,
                      icon: Icons.music_note,
                      iconColor: Colors.deepOrangeAccent,
                      bodySize: bodySize,
                    ),
                  ),
                ],
              ),

              SizedBox(height: sectionSpacing),

              Divider(height: 1, color: Colors.grey.shade200),

              SizedBox(height: sectionSpacing),

              // Skip / Love buttons (smaller in compact mode)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleActionButton(
                    icon: Icons.close,
                    color: const Color(0xFFFF5A5F),
                    tooltip: 'Skip',
                    size: buttonSize,
                    iconSize: buttonIcon,
                  ),
                  const SizedBox(width: 24),
                  _CircleActionButton(
                    icon: Icons.favorite,
                    color: const Color(0xFF24B36B),
                    tooltip: 'Love',
                    size: buttonSize,
                    iconSize: buttonIcon,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Header
class _ProfileHeader extends StatelessWidget {
  final Profile profile;
  final double avatarRadius;
  final double nameSize;
  final double titleSize;

  const _ProfileHeader({
    required this.profile,
    required this.avatarRadius,
    required this.nameSize,
    required this.titleSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF24B36B), width: 3),
          ),
          child: CircleAvatar(
            radius: avatarRadius,
            backgroundImage: NetworkImage(profile.photoUrl),
            backgroundColor: const Color(0xFFE8F5E9),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          profile.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: nameSize,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          profile.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: titleSize,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Bullet Section
class _BulletSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  final Color iconColor;
  final double bodySize;

  const _BulletSection({
    required this.title,
    required this.items,
    required this.icon,
    required this.iconColor,
    required this.bodySize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: bodySize + 1,
          ),
        ),
        const SizedBox(height: 6),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item,
                    softWrap: true,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: bodySize,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Small circular action button
class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final double size;
  final double iconSize;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.size,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 3,
      shape: const CircleBorder(),
      shadowColor: Colors.black.withOpacity(0.18),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          // TODO: handle actions
        },
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.96),
                color,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(icon, color: Colors.white, size: iconSize),
          ),
        ),
      ),
    );
  }
}
