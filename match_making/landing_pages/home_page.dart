import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';

void main() {
  runApp(AurumApp());
}

class AurumApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primary = Color(0xFFB48C4C);
    final backgroundLight = Color(0xFFFCFCFC);
    final backgroundDark = Color(0xFF1A1A1A);
    final textPrimaryLight = Color(0xFF1A1A1A);
    final textPrimaryDark = Color(0xFFFCFCFC);
    final textSecondaryLight = Color(0xFF666666);
    final textSecondaryDark = Color(0xFF999999);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurum',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: backgroundLight,
        primaryColor: primary,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textPrimaryLight,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: textPrimaryLight,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.cormorantGaramond(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textPrimaryLight,
          ),
          displayMedium: GoogleFonts.cormorantGaramond(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: textPrimaryLight,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: textPrimaryLight,
          ),
          bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: textSecondaryLight,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimaryLight),
        ),
      ),

      /* -------------------- DARK THEME -------------------- */
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        primaryColor: primary,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textPrimaryDark,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: textPrimaryDark,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.cormorantGaramond(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textPrimaryDark,
          ),
          displayMedium: GoogleFonts.cormorantGaramond(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: textPrimaryDark,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: textPrimaryDark,
          ),
          bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: textSecondaryDark,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimaryDark),
        ),
      ),

      home: HomePage(),
    );
  }
}

/* ============================================================= */
/* ========================= HOME UI ============================ */
/* ============================================================= */

class HomePage extends StatelessWidget {
  final primary = const Color(0xFFB48C4C); // Added const

  /* -------------------- LOGO -------------------- */
  Widget _logo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Iconify(
          EmojioneMonotone.tulip,
          color: primary,
          size: 32,
        ),
        const SizedBox(width: 8),
        Text(
          'Aurum',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  /* -------------------- NAV LINKS -------------------- */
  Widget _navLinks(double width, BuildContext context) {
    final style = GoogleFonts.plusJakartaSans(
      fontSize: width < 768 ? 12 : 14,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).textTheme.bodyMedium?.color,
    );

    // Show full navigation on large screens
    if (width >= 900) {
      return Row(
        children: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/philosophy');
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(40, 28),
            ),
            child: Text('Our Philosophy', style: style),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(40, 28),
            ),
            child: Text('Membership', style: style),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/login');
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(40, 28),
            ),
            child: Text('Log In', style: style),
          ),
        ],
      );
    }
    
    // Show compact menu for smaller screens
    return PopupMenuButton<int>(
      onSelected: (value) {
        switch (value) {
          case 0:
            Navigator.pushNamed(context, '/philosophy');
            break;
          case 1:
            // Membership action
            break;
          case 2:
            Navigator.pushNamed(context, '/login');
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 0, child: Text('Our Philosophy')),
        const PopupMenuItem(value: 1, child: Text('Membership')),
        const PopupMenuItem(value: 2, child: Text('Log In')),
      ],
      icon: Icon(
        Icons.more_vert, 
        color: Theme.of(context).textTheme.bodyMedium?.color,
        size: width < 400 ? 20 : 24,
      ),
    );
  }

  /* -------------------- HERO -------------------- */
  Widget _hero(BuildContext context, double width) {
    final bool isLarge = width >= 900;
    final bool isMedium = width >= 600;

    final double titleSize = isLarge
        ? 48
        : isMedium
        ? 40
        : 32;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isLarge ? 20 : 12), // Reduced from 32/20
      child: Column(
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              children: <Widget>[
                Text(
                  'Where Distinction Meets Devotion',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6), // Reduced from 10
                Text(
                  'Aurum is an exclusive, private community for accomplished individuals seeking a meaningful and lasting connection.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isLarge ? 17 : 15,
                    height: 1.4,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14), // Reduced from 22
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/signup');
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: const StadiumBorder(),
            ),
            child: const Text('Join the community'),
          ),
        ],
      ),
    );
  }

  /* -------------------- FEATURE ITEM -------------------- */
  Widget _featureItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Column(
      children: <Widget>[
        Icon(icon, size: 30, color: Theme.of(context).primaryColor), // Slightly reduced icon size
        const SizedBox(height: 6), // Reduced from 8
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3), // Reduced from 4
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ),
      ],
    );
  }

  /* -------------------- FEATURES GRID (WRAP FIXED) -------------------- */
  Widget _featuresGrid(BuildContext context, double width) {
    final int columns = width >= 1000
        ? 3
        : width >= 700
        ? 3
        : width >= 500
        ? 2
        : 1;

    final List<Widget> items = <Widget>[
      _featureItem(
        context,
        Icons.verified_user,
        'Vetted Community',
        'Our community is curated to ensure every member shares a common standard of ambition and achievement.',
      ),
      _featureItem(
        context,
        Icons.lock,
        'Absolute Privacy',
        'Your discretion is paramount. We employ advanced security measures to protect your identity and data.',
      ),
      _featureItem(
        context,
        Icons.favorite,
        'Meaningful Connections',
        'Go beyond the superficial. Our platform fosters deep, significant relationships built on shared values.',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10), // Reduced from 16
      child: Wrap(
        spacing: 16, // Slightly reduced horizontal spacing
        runSpacing: 12, // Reduced from 20
        alignment: WrapAlignment.center,
        children: items
            .map<Widget>((Widget item) =>
                SizedBox(width: (1100 / columns) - 16, child: item)) // Adjusted width based on new spacing
            .toList(),
      ),
    );
  }

  /* -------------------- FOOTER -------------------- */
  Widget _footer(BuildContext context) {
    final Color? color = Theme.of(context).textTheme.bodyMedium?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12), // Reduced from 20
      child: Column(
        children: <Widget>[
          Wrap(
            spacing: 16, // Slightly reduced
            runSpacing: 4, // Reduced from 6
            alignment: WrapAlignment.center,
            children: <Widget>[
              TextButton(onPressed: () {}, child: const Text('Privacy Policy')),
              TextButton(onPressed: () {}, child: const Text('Terms of Service')),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/contact');
                },
                child: const Text('Contact'),
              ),
            ],
          ),
          const SizedBox(height: 6), // Reduced from 10
          Wrap(
            spacing: 10, // Slightly reduced
            children: <Widget>[
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt_outlined),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.travel_explore_outlined),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.facebook)),
            ],
          ),
          const SizedBox(height: 6), // Reduced from 10
          Text(
            '© 2024 Aurum. All rights reserved.',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }

  /* -------------------- BUILD -------------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final bool showNav = width > 600;

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    children: <Widget>[
                      /* HEADER */
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10, // Reduced from 16
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[_logo(), _navLinks(width, context)],
                        ),
                      ),

                      /* HERO */
                      _hero(context, width),

                      /* DIVIDER */
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12), // Reduced from 20
                        child: Container(
                          width: 100, // Slightly reduced width
                          height: 1,
                          color:
                              Theme.of(context).brightness == Brightness.light
                              ? const Color(0xFFEAEAEA)
                              : const Color(0xFF333333),
                        ),
                      ),

                      /* SECTION TITLE */
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), // Added vertical padding
                        child: Column(
                          children: <Widget>[
                            Text(
                              'An Unparalleled Experience',
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 28, // Slightly reduced font size
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 5), // Reduced from 8
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 800),
                              child: Text(
                                'Discover the core pillars that define the Aurum standard of connection.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14, // Slightly reduced font size
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /* FEATURES */
                      _featuresGrid(context, width),

                      Divider(
                        height: 1, // Already 1, effectively 0 vertical space
                        color: Theme.of(context).brightness == Brightness.light
                            ? const Color(0xFFEAEAEA)
                            : const Color(0xFF333333),
                      ),
                      const SizedBox(height: 8), // Add a small gap before footer

                      /* FOOTER */
                      _footer(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}