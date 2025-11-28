import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'profile_card_widget.dart';
import '../hamburgermenu/hamburgermenu.dart';
import '../controllers/match_controller.dart';

void main() {
  runApp(const AurumMatchesApp());
}

class AurumMatchesApp extends StatelessWidget {
  const AurumMatchesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Aurum — Discover Matches",
      home: const DiscoverMatchesPage(),
    );
  }
}

class DiscoverMatchesPage extends StatefulWidget {
  const DiscoverMatchesPage({super.key});

  static const gold = Color(0xFFC0A062);
  static const textPrimary = Color(0xFF3B3A36);
  static const textSecondary = Color(0xFF8A8680);

  @override
  State<DiscoverMatchesPage> createState() => _DiscoverMatchesPageState();
}

class _DiscoverMatchesPageState extends State<DiscoverMatchesPage> {
  bool _filtersVisible = false;

  void _showFilters() {
    setState(() {
      _filtersVisible = !_filtersVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> options = [
      "All",
      "Daily Matches",
      "Interest Received",
      "Shortlisted",
      "Who Viewed Me",
      "Mutual Matches",
      "Recently Viewed",
      "Who I Recommended",
      "Nearby",
      "Premium Users",
      "Favorites",
      "Verified",
      "Top Picks",
      "Recommended",
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = width < 800 ? width / 800 : 1.0;
        final isMobile = width < 600;

        return DefaultTabController(
          length: 7,
          child: Scaffold(
            backgroundColor: const Color(0xFFF9F7E2),
            // body: SafeArea(
            body: SafeArea(top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: isMobile ? 16 : 32,
                  right: isMobile ? 16 : 32,
                  // top: isMobile ? 16 : 0,
                  top: 0, // reduced top padding

                  bottom: isMobile ? 16 : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isMobile)
                      _HeaderBar(isMobile: isMobile),
                    // if (isMobile)
                    //   const SizedBox(height: 16),
                    // if (isMobile)
                      // _MatchesTabBar(isMobile: isMobile),
                    // if (isMobile)
                    //   const SizedBox(height: 16),
                    if (isMobile)
                      _MobileTitleWithFilters(
                        options: options,
                        scale: scale,
                        showFilters: _showFilters,
                        filtersVisible: _filtersVisible,
                      ),
                    if (isMobile)
                      const SizedBox(height: 8),
                    if (!isMobile)
                      _CompactDesktopHeader(
                        options: options,
                        scale: scale,
                        width: width,
                      ),

                    Expanded(
                      child: TabBarView(
                        children: List.generate(
                          7,
                          (index) =>
                              _MatchesGrid(isMobile: isMobile, scale: scale),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompactDesktopHeader extends StatefulWidget {
  final List<String> options;
  final double scale;
  final double width;

  const _CompactDesktopHeader({
    required this.options,
    required this.scale,
    required this.width,
  });

  @override
  State<_CompactDesktopHeader> createState() => _CompactDesktopHeaderState();
}

class _CompactDesktopHeaderState extends State<_CompactDesktopHeader> {
  final ScrollController _scrollController = ScrollController();
  int _menuClickCount = 0;
  DateTime? _firstClickTime;
  bool _isPremiumUser = false; // TODO: Get from user profile

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleMenuClick() {
    final now = DateTime.now();
    
    if (_firstClickTime == null || now.difference(_firstClickTime!).inSeconds > 3) {
      _menuClickCount = 1;
      _firstClickTime = now;
    } else {
      _menuClickCount++;
    }

    if (_menuClickCount >= 5) {
      _showHamburgerMenu();
      _menuClickCount = 0;
      _firstClickTime = null;
    } else if (!_isPremiumUser) {
      _showLockedDialog();
    }
  }

  void _showHamburgerMenu() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450, maxHeight: 600),
          child: MatchmakingMenuPage(isDialog: true),
        ),
      ),
    );
  }

  void _showLockedDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(32),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock, size: 48, color: DiscoverMatchesPage.gold),
              const SizedBox(height: 16),
              Text(
                'Exclusive Feature',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: DiscoverMatchesPage.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'This premium concierge service is available exclusively to our Diamond members.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: DiscoverMatchesPage.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DiscoverMatchesPage.gold,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(
                  'Understood',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7E2),
        border: Border(
          bottom: BorderSide(
            color: DiscoverMatchesPage.gold.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: DiscoverMatchesPage.textPrimary,
              ),
              const SizedBox(width: 12),
              Text(
                "Aurum",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  color: DiscoverMatchesPage.gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 32),
              Text(
                "Discover Matches",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: DiscoverMatchesPage.textPrimary,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: TabBar(
                  isScrollable: true,
                  indicatorColor: DiscoverMatchesPage.gold,
                  indicatorWeight: 2,
                  // remove extra padded area:
                  indicatorPadding: EdgeInsets.zero,
                  labelColor: DiscoverMatchesPage.textPrimary,
                  unselectedLabelColor: DiscoverMatchesPage.textSecondary,
                  labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13),
                  tabs: const [
                    Tab(text: "All"),
                    Tab(text: "Daily Matches"),
                    Tab(text: "Interest Received"),
                    Tab(text: "Shortlisted"),
                    Tab(text: "Viewed Me"),
                    Tab(text: "Recently Viewed"),
                    Tab(text: "Mutual Matches"),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Stack(
                children: [
                  IconButton(
                    onPressed: _handleMenuClick,
                    icon: const Icon(
                      Icons.menu_rounded,
                      size: 22,
                      color: DiscoverMatchesPage.textPrimary,
                    ),
                  ),
                  if (!_isPremiumUser)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Icon(
                        Icons.lock,
                        size: 12,
                        color: DiscoverMatchesPage.gold,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: Listener(
              onPointerSignal: (ps) {
                try {
                  final delta = (ps as dynamic).scrollDelta;
                  _scrollController.jumpTo(
                    _scrollController.offset + delta.dy,
                  );
                } catch (_) {}
              },
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                controller: _scrollController,
                itemCount: widget.options.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  return _OptionButton(
                    label: widget.options[i],
                    scaleFactor: widget.scale,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileTitleWithFilters extends StatelessWidget {
  final List<String> options;
  final double scale;
  final VoidCallback showFilters;
  final bool filtersVisible;

  const _MobileTitleWithFilters({
    required this.options,
    required this.scale,
    required this.showFilters,
    required this.filtersVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Discover",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: DiscoverMatchesPage.textPrimary,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    "Matches",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      color: DiscoverMatchesPage.textSecondary,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: showFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: DiscoverMatchesPage.gold,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
              ),
              child: Text(
                "Filters",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        if (filtersVisible) const SizedBox(height: 12),
        if (filtersVisible)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7E2D9)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final opt in options)
                  _OptionButton(label: opt, scaleFactor: scale),
              ],
            ),
          ),
      ],
    );
  }
}

class _HeaderBar extends StatefulWidget {
  final bool isMobile;
  const _HeaderBar({required this.isMobile});

  @override
  State<_HeaderBar> createState() => _HeaderBarState();
}

class _HeaderBarState extends State<_HeaderBar> {
  int _menuClickCount = 0;
  DateTime? _firstClickTime;
  bool _isPremiumUser = false;

  void _handleMenuClick() {
    final now = DateTime.now();
    
    if (_firstClickTime == null || now.difference(_firstClickTime!).inSeconds > 3) {
      _menuClickCount = 1;
      _firstClickTime = now;
    } else {
      _menuClickCount++;
    }

    if (_menuClickCount >= 5) {
      _showHamburgerMenu();
      _menuClickCount = 0;
      _firstClickTime = null;
    } else if (!_isPremiumUser) {
      _showLockedDialog();
    }
  }

  void _showHamburgerMenu() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450, maxHeight: 600),
          child: MatchmakingMenuPage(isDialog: true),
        ),
      ),
    );
  }

  void _showLockedDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(32),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock, size: 48, color: DiscoverMatchesPage.gold),
              const SizedBox(height: 16),
              Text(
                'Exclusive Feature',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: DiscoverMatchesPage.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'This premium concierge service is available exclusively to our Diamond members.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: DiscoverMatchesPage.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DiscoverMatchesPage.gold,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(
                  'Understood',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: DiscoverMatchesPage.textPrimary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "Aurum",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 24,
              color: DiscoverMatchesPage.gold,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: _handleMenuClick,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(
                Icons.menu_rounded,
                size: 26,
                color: DiscoverMatchesPage.textPrimary,
              ),
            ),
            if (!_isPremiumUser)
              Positioned(
                right: 0,
                top: 0,
                child: Icon(
                  Icons.lock,
                  size: 14,
                  color: DiscoverMatchesPage.gold,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MatchesTabBar extends StatelessWidget {
  final bool isMobile;
  const _MatchesTabBar({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: true,
      indicatorColor: DiscoverMatchesPage.gold,
      labelColor: DiscoverMatchesPage.textPrimary,
      unselectedLabelColor: DiscoverMatchesPage.textSecondary,
      tabs: const [
        Tab(text: "All"),
        Tab(text: "Daily Matches"),
        Tab(text: "Interest Received"),
        Tab(text: "Shortlisted"),
        Tab(text: "Viewed Me"),
        Tab(text: "Recently Viewed"),
        Tab(text: "Mutual Matches"),
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final double scaleFactor;
  const _OptionButton({required this.label, required this.scaleFactor});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: DiscoverMatchesPage.gold,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
        padding: EdgeInsets.symmetric(
          horizontal: 16 * scaleFactor,
          vertical: 10 * scaleFactor,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14 * scaleFactor,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _MatchesGrid extends StatefulWidget {
  final bool isMobile;
  final double scale;
  const _MatchesGrid({required this.isMobile, required this.scale});

  @override
  State<_MatchesGrid> createState() => _MatchesGridState();
}

class _MatchesGridState extends State<_MatchesGrid> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MatchController>().discoverMatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MatchController>(
      builder: (context, matchController, child) {
        if (matchController.isLoading && matchController.matches.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final profiles = matchController.matches.map((match) => Profile(
          name: match.name,
          age: match.age,
          title: 'Software Engineer & Cultural Enthusiast',
          tagline: 'Building Tomorrow, Honoring Yesterday',
          photoUrl: match.photoUrl ?? 'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg',
          location: match.location,
          education: match.education,
          tags: ['Ambitious', 'Family Values', 'Adventurous'],
          about: match.bio ?? 'Creating meaningful technology by day, exploring classical arts by night.',
          lookingFor: ['Genuine Connection', 'Shared Values', 'Mutual Growth'],
          interests: match.interests,
          verified: match.verified,
          premium: match.premium,
        )).toList();

        return LayoutBuilder(
          builder: (ctx, constraints) {
            int columns = 1;
            if (constraints.maxWidth > 1100)
              columns = 4;
            else if (constraints.maxWidth > 900)
              columns = 3;
            else if (constraints.maxWidth > 600)
              columns = 2;

            return GridView.builder(
              padding: const EdgeInsets.only(top: 20),
              itemCount: profiles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, index) {
                final profile = profiles[index];
                final matchProfile = matchController.matches[index];
                return ProfileCard(
                  profile: profile,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Open details for ${profile.name}')),
                    );
                  },
                  onSkip: () async {
                    await matchController.passProfile(matchProfile.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Skipped ${profile.name}')),
                      );
                    }
                  },
                  onLove: () async {
                    final isMutual = await matchController.likeProfile(matchProfile.id);
                    if (mounted) {
                      if (isMutual) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('🎉 Mutual match with ${profile.name}!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Liked ${profile.name}')),
                        );
                      }
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
