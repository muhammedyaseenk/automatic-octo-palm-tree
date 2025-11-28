import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(const AurumApp());
}

class AurumApp extends StatelessWidget {
  const AurumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurum - Where Legacies Begin',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFD4AF37),
        scaffoldBackgroundColor: const Color(0xFFFDFDFD),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: const Color(0xFF1A1A1A),
            displayColor: const Color(0xFF1A1A1A),
          ),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFD4AF37),
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: const Color(0xFFE5E5E5),
            displayColor: const Color(0xFFE5E5E5),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const AurumHomePage(),
    );
  }
}

class AurumHomePage extends StatelessWidget {
  const AurumHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        children: [
          // Background Ornament
          Positioned.fill(
            child: CustomPaint(
              painter: BackgroundOrnamentPainter(isDark: isDark),
            ),
          ),
          Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'A',
                      style: GoogleFonts.cormorant(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFE5E5E5)
                            : const Color(0xFF1A1A1A),
                      ),
                    ),
                    Row(
                      children: [
                        NavLink(text: 'Philosophy', isDark: isDark),
                        const SizedBox(width: 20),
                        NavLink(text: 'Membership', isDark: isDark),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  // Wrapped the inner Column with SingleChildScrollView to prevent overflow
                  // when the content height exceeds the available space.
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo SVG
                        SizedBox(
                          height: 80,
                          width: 80,
                          child: SvgPicture.string(
                            '''<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<defs>
<linearGradient gradientUnits="userSpaceOnUse" id="logoGrad" x1="32" x2="32" y1="0" y2="64">
<stop offset="0%" stop-color="#E5CA8B"/>
<stop offset="100%" stop-color="#B89B2E"/>
</linearGradient>
</defs>
<path d="M49.3333 64C45.6667 64 42.5556 57.1429 40.8889 49.1429C39.2222 57.1429 36.1111 64 32.4444 64C28.7778 64 25.6667 57.1429 24 49.1429C22.3333 57.1429 19.2222 64 15.5556 64C10.2222 64 5.33333 50.2857 5.33333 32C5.33333 13.7143 10.2222 0 15.5556 0C19.2222 0 22.3333 6.85714 24 14.8571C25.6667 6.85714 28.7778 0 32.4444 0C36.1111 0 39.2222 6.85714 40.8889 14.8571C42.5556 6.85714 45.6667 0 49.3333 0C54.6667 0 59.5556 13.7143 59.5556 32C59.5556 50.2857 54.6667 64 49.3333 64Z" fill="url(#logoGrad)"/>
</svg>''',
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Aurum Title
                        Text(
                          'Aurum',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cormorant(
                            fontSize: 100,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 8,
                            color: isDark
                                ? const Color(0xFFE5E5E5)
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Where Legacies Begin',
                          style: GoogleFonts.cormorant(
                            fontSize: 28,
                            fontStyle: FontStyle.italic,
                            color: isDark
                                ? const Color(0xFF999999)
                                : const Color(0xFF666666),
                          ),
                        ),
                        const SizedBox(height: 48),
                        // Enter Button
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 48,
                                vertical: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                                side: BorderSide(
                                  color: isDark
                                      ? const Color(0xFFB89B2E)
                                      : const Color(0xFFB89B2E),
                                  width: 1.5,
                                ),
                              ),
                              backgroundColor: Colors.transparent,
                              foregroundColor: isDark
                                  ? const Color(0xFFB89B2E)
                                  : const Color(0xFFB89B2E),
                              textStyle: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 6,
                              ),
                            ),
                            child: const Text('Enter'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  '© 2024 Aurum. All Rights Reserved. For the Discerning Few.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: isDark
                        ? const Color(0xFF999999).withOpacity(0.7)
                        : const Color(0xFF666666).withOpacity(0.7),
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NavLink extends StatelessWidget {
  final String text;
  final bool isDark;
  const NavLink({required this.text, required this.isDark, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w300,
        letterSpacing: 2,
        color: isDark ? const Color(0xFF999999) : const Color(0xFF666666),
      ),
    );
  }
}

// Custom painter for background ornament lines
class BackgroundOrnamentPainter extends CustomPainter {
  final bool isDark;
  BackgroundOrnamentPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? const Color(0xFFB89B2E).withOpacity(0.2)
          : const Color(0xFFDCB767).withOpacity(0.2)
      ..strokeWidth = 1.5;

    // Vertical center line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );

    // Four corners decoration lines
    final cornerLength = 50.0;
    final offset = 20.0;

    // Top-left
    canvas.drawLine(
      Offset(offset, offset),
      Offset(offset, offset + cornerLength),
      paint,
    );
    canvas.drawLine(
      Offset(offset, offset),
      Offset(offset + cornerLength, offset),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - offset, offset),
      Offset(size.width - offset, offset + cornerLength),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset - cornerLength, offset),
      Offset(size.width - offset, offset),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(offset, size.height - offset - cornerLength),
      paint,
    );
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(offset + cornerLength, size.height - offset),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - offset, size.height - offset),
      Offset(size.width - offset, size.height - offset - cornerLength),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset - cornerLength, size.height - offset),
      Offset(size.width - offset, size.height - offset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}