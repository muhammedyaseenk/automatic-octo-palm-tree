import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const AurumApp());
}

// ---------------- Colors ----------------

const gold600 = Color(0xFFD4AF37);
const gold700 = Color(0xFFB89B2E);
const gold300 = Color(0xFFE2D193);
const gold900 = Color(0xFF705D1C);

const backgroundLight = Color(0xFFFFFFFF);
const backgroundDark = Color(0xFF121212);

final _lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: backgroundLight,
  textTheme: GoogleFonts.interTextTheme(),
  appBarTheme: const AppBarTheme(
    surfaceTintColor: Colors.transparent, // Prevents default surface tint in light mode
  ),
);

final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: backgroundDark,
  textTheme: GoogleFonts.interTextTheme(
    ThemeData(brightness: Brightness.dark).textTheme, // Apply dark text theme
  ),
  appBarTheme: const AppBarTheme(
    surfaceTintColor: Colors.transparent, // Prevents default surface tint in dark mode
  ),
);

// ---------------- Data Models ----------------

class AurumCardData {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;

  const AurumCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.filled = false,
  });
}

class AurumNavItemData {
  final IconData icon;
  final String label;

  const AurumNavItemData({
    required this.icon,
    required this.label,
  });
}

class AurumAppData extends ChangeNotifier {
  final String appTitle;
  final IconData appBarIcon;
  int _notificationCount;
  final String profileAvatarUrl;
  final String welcomeMessage;
  final String welcomeSubtitle;
  final List<AurumCardData> cardData;
  final List<AurumNavItemData> navItems;
  int _selectedNavIndex;

  AurumAppData()
      : appTitle = "Aurum",
        appBarIcon = Icons.change_history,
        _notificationCount = 1, // Example: 1 unread notification
        profileAvatarUrl =
            "https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg",
        welcomeMessage = "Welcome Back, Amelia",
        welcomeSubtitle = "Your journey to everlasting love continues.",
        cardData = const [
          AurumCardData(
            icon: Icons.favorite,
            title: "Daily Matches",
            subtitle: "5 new exceptional profiles await",
            filled: true,
          ),
          AurumCardData(
            icon: Icons.visibility,
            title: "Profile Views",
            subtitle: "12 people viewed your profile",
          ),
          AurumCardData(
            icon: Icons.mark_chat_unread,
            title: "New Messages",
            subtitle: "3 unread conversations",
          ),
          AurumCardData(
            icon: Icons.verified_user,
            title: "Complete Your Profile",
            subtitle: "85% complete - Add more photos",
          ),
        ],
        navItems = const [
          AurumNavItemData(icon: Icons.diamond, label: "Home"),
          AurumNavItemData(icon: Icons.favorite_border, label: "Matches"),
          AurumNavItemData(icon: Icons.chat_bubble_outline, label: "Messages"),
          AurumNavItemData(icon: Icons.person_outline, label: "Profile"),
        ],
        _selectedNavIndex = 0;

  int get notificationCount => _notificationCount;
  int get selectedNavIndex => _selectedNavIndex;

  void updateSelectedNavIndex(int index) {
    if (_selectedNavIndex != index) {
      _selectedNavIndex = index;
      notifyListeners();
    }
  }

  void clearNotifications() {
    if (_notificationCount > 0) {
      _notificationCount = 0;
      notifyListeners();
    }
  }
}

// ---------------- Main App Widget ----------------

class AurumApp extends StatelessWidget {
  const AurumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AurumAppData>(
      create: (context) => AurumAppData(),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: ThemeMode.system,
          home: const AurumHome(),
        );
      },
    );
  }
}

// ---------------- Main Page ----------------

class AurumHome extends StatelessWidget {
  const AurumHome({super.key});

  @override
  Widget build(BuildContext context) {
    final aurumAppData = context.watch<AurumAppData>();

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
        foregroundColor: Theme.of(context).brightness == Brightness.light
            ? Colors.black87
            : Colors.white70,
        title: Row(
          children: [
            Icon(aurumAppData.appBarIcon, color: gold700, size: 32),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                aurumAppData.appTitle,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: gold900,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                // Fix 3: AppBar actions horizontal overflow.
                // Reducing icon size can sometimes help, but the main issue
                // was often the CircleAvatar's size. No change needed here
                // as CircleAvatar's radius is reduced.
                icon: const Icon(Icons.notifications_none_rounded, size: 24),
                onPressed: () {
                  aurumAppData.clearNotifications();
                },
              ),
              if (aurumAppData.notificationCount > 0)
                Positioned(
                  right: 10,
                  top: 12,
                  child: Container(
                    height: 12,
                    width: 12,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              // Fix 3: Reduced radius to prevent AppBar actions horizontal overflow.
              radius: 18, 
              backgroundColor: Colors.grey,
              backgroundImage: NetworkImage(aurumAppData.profileAvatarUrl),
            ),
          ),
        ],
      ),

      // ---------------- Body ----------------
      body: Stack(
        children: [
          // radial gold glow
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.8),
                  radius: 1.2,
                  colors: [gold600.withOpacity(0.05), Colors.transparent],
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  aurumAppData.welcomeMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 56,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  aurumAppData.welcomeSubtitle,
                  style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.grey[600]
                          : Colors.grey[400]),
                ),

                const SizedBox(height: 40),

                // --------------- Cards Grid --------------
                AurumCardGrid(
                  cards: aurumAppData.cardData,
                ),
              ],
            ),
          ),
        ],
      ),

      // ---------------- Bottom Navigation ----------------
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
          border: Border(
              top: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? gold300.withOpacity(0.5)
                      : Colors.grey.withOpacity(0.2))),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        height: 80.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: aurumAppData.navItems.asMap().entries.map<Widget>((entry) {
            final int index = entry.key;
            final AurumNavItemData navItemData = entry.value;
            // Fix 2: Use Expanded widgets for nav items to distribute space evenly and prevent horizontal overflow.
            return Expanded( 
              child: AurumNavItem(
                icon: navItemData.icon,
                label: navItemData.label,
                selected: index == aurumAppData.selectedNavIndex,
                onTap: () => aurumAppData.updateSelectedNavIndex(index),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ---------------- Grid Widget ----------------

class AurumCardGrid extends StatelessWidget {
  final List<AurumCardData> cards;

  const AurumCardGrid({
    required this.cards,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final crossAxisCount = availableWidth > 600 ? 2 : 1;
            const double mainAxisSpacing = 20;
            const double crossAxisSpacing = 20;

            double itemWidth;
            if (crossAxisCount == 1) {
              itemWidth = availableWidth;
            } else {
              itemWidth = (availableWidth - crossAxisSpacing) / crossAxisCount;
            }

            const double targetCardHeight = 160.0;
            final double calculatedChildAspectRatio = itemWidth / targetCardHeight;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              childAspectRatio: calculatedChildAspectRatio,
              mainAxisSpacing: mainAxisSpacing,
              crossAxisSpacing: crossAxisSpacing,
              children: cards.map<Widget>((cardData) {
                return AurumCardItem(
                  icon: cardData.icon,
                  title: cardData.title,
                  subtitle: cardData.subtitle,
                  filled: cardData.filled,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

// ---------------- Card Item Widget ----------------

class AurumCardItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;

  const AurumCardItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.filled = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDarkMode ? gold700.withOpacity(0.4) : gold300.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 3),
            blurRadius: 12,
            color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: gold600.withOpacity(0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: gold700, size: 32),
                ),
                // Fix 1: Reduced spacing to prevent horizontal overflow in AurumCardItem on small screens.
                const SizedBox(width: 10), 
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                            fontSize: 14,
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward,
              color: isDarkMode ? Colors.white54 : Colors.black38),
        ],
      ),
    );
  }
}

// ---------------- Bottom Nav Item Widget ----------------

class AurumNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AurumNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: selected ? gold700 : Colors.grey, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              // Fix 4: Reduced font size to resolve minor vertical overflow (1 pixel) in AurumNavItem.
              fontSize: 10, 
              color: selected ? gold700 : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}