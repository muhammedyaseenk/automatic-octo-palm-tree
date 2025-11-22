import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';

class PhilosophyPage extends StatelessWidget {
  const PhilosophyPage({super.key});

  static const double maxContentWidth = 960;

  // SVG string copied from your HTML header (kept compact)
  final String _logoSvg = '''
<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
  <path d="M39.5563 34.1455V13.8546C39.5563 15.708 36.8773 17.3437 32.7927 18.3189C30.2914 18.916 27.263 19.2655 24 19.2655C20.737 19.2655 17.7086 18.916 15.2073 18.3189C11.1227 17.3437 8.44365 15.708 8.44365 13.8546V34.1455C8.44365 35.9988 11.1227 37.6346 15.2073 38.6098C17.7086 39.2069 20.737 39.5564 24 39.5564C27.263 39.5564 30.2914 39.2069 32.7927 38.6098C36.8773 37.6346 39.5563 35.9988 39.5563 34.1455Z" fill="currentColor"/>
  <path clip-rule="evenodd" d="M10.4485 13.8519C10.4749 13.9271 10.6203 14.246 11.379 14.7361C12.298 15.3298 13.7492 15.9145 15.6717 16.3735C18.0007 16.9296 20.8712 17.2655 24 17.2655C27.1288 17.2655 29.9993 16.9296 32.3283 16.3735C34.2508 15.9145 35.702 15.3298 36.621 14.7361C37.3796 14.246 37.5251 13.9271 37.5515 13.8519C37.5287 13.7876 37.4333 13.5973 37.0635 13.2931C36.5266 12.8516 35.6288 12.3647 34.343 11.9175C31.79 11.0295 28.1333 10.4437 24 10.4437C19.8667 10.4437 16.2099 11.0295 13.657 11.9175C12.3712 12.3647 11.4734 12.8516 10.9365 13.2931C10.5667 13.5973 10.4713 13.7876 10.4485 13.8519ZM37.5563 18.7877C36.3176 19.3925 34.8502 19.8839 33.2571 20.2642C30.5836 20.9025 27.3973 21.2655 24 21.2655C20.6027 21.2655 17.4164 20.9025 14.7429 20.2642C13.1498 19.8839 11.6824 19.3925 10.4436 18.7877V34.1275C10.4515 34.1545 10.5427 34.4867 11.379 35.027C12.298 35.6207 13.7492 36.2054 15.6717 36.6644C18.0007 37.2205 20.8712 37.5564 24 37.5564C27.1288 37.5564 29.9993 37.2205 32.3283 36.6644C34.2508 36.2054 35.702 35.6207 36.621 35.027C37.4573 34.4867 37.5485 34.1546 37.5563 34.1275V18.7877ZM41.5563 13.8546V34.1455C41.5563 36.1078 40.158 37.5042 38.7915 38.3869C37.3498 39.3182 35.4192 40.0389 33.2571 40.5551C30.5836 41.1934 27.3973 41.5564 24 41.5564C20.6027 41.5564 17.4164 41.1934 14.7429 40.5551C12.5808 40.0389 10.6502 39.3182 9.20848 38.3869C7.84205 37.5042 6.44365 36.1078 6.44365 34.1455L6.44365 13.8546C6.44365 12.2684 7.37223 11.0454 8.39581 10.2036C9.43325 9.3505 10.8137 8.67141 12.343 8.13948C15.4203 7.06909 19.5418 6.44366 24 6.44366C28.4582 6.44366 32.5797 7.06909 35.657 8.13948C37.1863 8.67141 38.5667 9.3505 39.6042 10.2036C40.6278 11.0454 41.5563 12.2684 41.5563 13.8546Z" fill="currentColor" fill-rule="evenodd"/>
</svg>
''';

  // Helper: pick sizes based on width (mimic tailwind breakpoints)
  double _responsiveFontSize(double width, {required double sm, required double md, required double lg}) {
    if (width >= 1024) return lg; // lg
    if (width >= 768) return md; // md
    return sm; // base / sm
  }

  EdgeInsets _responsiveHorizontalPadding(double width) {
    if (width >= 1024) return const EdgeInsets.symmetric(horizontal: 40);
    if (width >= 768) return const EdgeInsets.symmetric(horizontal: 20);
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Color(0xFFE0E0E0) : Color(0xFF333333);
    final textSecondary = isDark ? Color(0xFFA0A0A0) : Color(0xFF888888);

    final w = MediaQuery.of(context).size.width;
    final horizontalPadding = _responsiveHorizontalPadding(w);
    final isMobile = w < 768;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: horizontalPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header row (logo + nav)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: isMobile ? 12.0 : 16.0),
                      child: Row(
                        children: [
                          // Logo + Title
                          Row(
                            children: [
                              Iconify(
                                EmojioneMonotone.tulip,
                                color: Theme.of(context).primaryColor,
                                size: isMobile ? 28 : 32,
                              ),
                              SizedBox(width: isMobile ? 6 : 8),
                              Text(
                                'Aurum',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  fontSize: isMobile ? 18 : 20,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Responsive nav: hide the inline nav below md (768)
                          if (!isMobile)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/');
                                  },
                                  child: Text('Home', style: TextStyle(color: textPrimary)),
                                ),
                                const SizedBox(width: 16),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/contact');
                                  },
                                  child: Text('Contact', style: TextStyle(color: textPrimary)),
                                ),
                                const SizedBox(width: 16),
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Philosophy',
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/login');
                                  },
                                  child: Text('Login', style: TextStyle(color: textPrimary)),
                                ),
                                const SizedBox(width: 16),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(context).primaryColor,
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    minimumSize: const Size(84, 40),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/signup');
                                  },
                                  child: const Text('Apply'),
                                ),
                              ],
                            )
                          else
                            // small screen: show a single Apply + menu icon
                            Row(
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(context).primaryColor,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    minimumSize: const Size(60, 32),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/signup');
                                  },
                                  child: const Text('Apply', style: TextStyle(fontSize: 14)),
                                ),
                                const SizedBox(width: 8),
                                PopupMenuButton<int>(
                                  onSelected: (value) {
                                    switch (value) {
                                      case 0:
                                        Navigator.pushNamed(context, '/');
                                        break;
                                      case 1:
                                        Navigator.pushNamed(context, '/contact');
                                        break;
                                      case 2:
                                        // Already on philosophy page
                                        break;
                                      case 3:
                                        Navigator.pushNamed(context, '/login');
                                        break;
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(value: 0, child: Text('Home')),
                                    const PopupMenuItem(value: 1, child: Text('Contact')),
                                    const PopupMenuItem(value: 2, child: Text('Philosophy')),
                                    const PopupMenuItem(value: 3, child: Text('Login')),
                                  ],
                                  icon: Icon(Icons.more_vert, color: textPrimary, size: isMobile ? 20 : 24),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: isMobile ? 16 : 24),

                    // Main content
                    Text(
                      'Our Guiding Principles',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: _responsiveFontSize(w, sm: 24, md: 40, lg: 56),
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: isMobile ? 12 : 16),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isMobile ? w * 0.95 : 720),
                      child: Text(
                        'Aurum is founded on the belief that true connection is a rare and precious art. We are dedicated to fostering genuine, lasting relationships for a select few who seek more than the ephemeral.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: _responsiveFontSize(w, sm: 14, md: 16, lg: 18),
                          color: textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    SizedBox(height: isMobile ? 6 : 8),
                    Container(height: 2, width: isMobile ? 64 : 96, color: Theme.of(context).primaryColor),
                    SizedBox(height: isMobile ? 20 : 32),

                    // Mission
                    Text(
                      'Our Mission',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: _responsiveFontSize(w, sm: 20, md: 30, lg: 36),
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: isMobile ? 3 : 4),
                    Container(height: 2, width: isMobile ? 48 : 64, color: Theme.of(context).primaryColor),
                    SizedBox(height: isMobile ? 12 : 16),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isMobile ? w * 0.95 : 820),
                      child: Text(
                        'To cultivate an exclusive sanctuary where discerning individuals can forge profound, long-lasting connections, redefining the pursuit of love through integrity, authenticity, and a shared commitment to the extraordinary.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: _responsiveFontSize(w, sm: 15, md: 18, lg: 20),
                          color: textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    SizedBox(height: isMobile ? 20 : 32),

                    // Principles list
                    _Principle(
                      title: 'Exclusivity & Curation',
                      description:
                          'Our commitment is to quality over quantity. We employ a meticulous vetting process to cultivate a high-caliber, like-minded community. Every member is here with intention, ensuring that each potential connection is built on a foundation of shared values and aspirations.',
                      titleSize: _responsiveFontSize(w, sm: 18, md: 24, lg: 28),
                      textPrimary: textPrimary,
                      paraWidth: isMobile ? w * 0.95 : 720,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 24),
                    _Principle(
                      title: 'Depth & Authenticity',
                      description:
                          'We move beyond the superficial. Aurum\'s platform is designed to encourage genuine self-expression and meaningful dialogue. We believe that vulnerability and authenticity are the cornerstones of a profound connection, and our features are crafted to reveal the person, not just the profile.',
                      titleSize: _responsiveFontSize(w, sm: 18, md: 24, lg: 28),
                      textPrimary: textPrimary,
                      paraWidth: isMobile ? w * 0.95 : 720,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 24),
                    _Principle(
                      title: 'The Pursuit of Enduring Love',
                      description:
                          'Our ultimate goal is to facilitate relationships with long-term potential, not fleeting encounters. We champion the journey towards a committed partnership, providing a sophisticated and private environment where lasting love can truly blossom.',
                      titleSize: _responsiveFontSize(w, sm: 18, md: 24, lg: 28),
                      textPrimary: textPrimary,
                      paraWidth: isMobile ? w * 0.95 : 720,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 20 : 32),

                    Text(
                      'Your journey towards a meaningful connection begins here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: _responsiveFontSize(w, sm: 15, md: 18, lg: 20),
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: isMobile ? 12 : 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 24 : 32, 
                          vertical: isMobile ? 12 : 16
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/signup');
                      },
                      child: Text(
                        'Apply for Membership',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: _responsiveFontSize(w, sm: 14, md: 16, lg: 18), 
                          fontWeight: FontWeight.w700
                        ),
                      ),
                    ),

                    SizedBox(height: isMobile ? 32 : 48),

                    // Footer with border-top
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: isDark ? const Color(0xFF222222) : const Color(0xFFe6e6e6))),
                      ),
                      padding: EdgeInsets.symmetric(vertical: isMobile ? 16 : 24),
                      child: Column(
                        children: [
                          Text('© 2024 Aurum. All rights reserved.', 
                            style: TextStyle(fontSize: isMobile ? 12 : 14, color: textSecondary)),
                          SizedBox(height: isMobile ? 6 : 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () {}, 
                                child: Text('Terms of Service', 
                                  style: TextStyle(color: textSecondary, fontSize: isMobile ? 12 : 14))
                              ),
                              TextButton(
                                onPressed: () {}, 
                                child: Text('Privacy Policy', 
                                  style: TextStyle(color: textSecondary, fontSize: isMobile ? 12 : 14))
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Principle extends StatelessWidget {
  final String title;
  final String description;
  final double titleSize;
  final Color textPrimary;
  final double paraWidth;
  final bool isMobile;

  const _Principle({
    Key? key,
    required this.title,
    required this.description,
    required this.titleSize,
    required this.textPrimary,
    required this.paraWidth,
    required this.isMobile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(fontSize: titleSize, fontWeight: FontWeight.w700, color: textPrimary)),
        SizedBox(height: isMobile ? 6 : 8),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: paraWidth),
          child: Text(description, 
            textAlign: TextAlign.center, 
            style: TextStyle(
              fontSize: isMobile ? 14 : 16, 
              color: textPrimary, 
              height: 1.5
            )
          ),
        )
      ],
    );
  }
}