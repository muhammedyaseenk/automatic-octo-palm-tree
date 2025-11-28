// // lib/match_making/intr_page.dart

// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'login_page.dart';

// /// DESIGN CANVAS SETTINGS
// const double designWidth = 1366;
// const double designHeight = 768;

// class AurumHomePage extends StatelessWidget {
//   const AurumHomePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     const gold = Color(0xFFB89B2E);

//     return Scaffold(
//       body: Stack(
//         children: [
//           Positioned.fill(
//             child: CustomPaint(
//               painter: BackgroundOrnamentPainter(isDark: isDark),
//             ),
//           ),

//           Center(
//             child: FittedBox(
//               fit: BoxFit.contain,
//               alignment: Alignment.center,
//               child: SizedBox(
//                 width: designWidth,
//                 height: designHeight,
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 68.0,
//                     vertical: 24.0,
//                   ),
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 80),

//                       Expanded(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const SizedBox(
//                               width: 1,
//                               height: 64,
//                               child: ColoredBox(color: Colors.transparent),
//                             ),

//                             SizedBox(
//                               width: 180,
//                               height: 180,
//                               child: SvgPicture.string(
//                                 _logoSvgString,
//                                 fit: BoxFit.contain,
//                               ),
//                             ),

//                             const SizedBox(height: 18),

//                             Text(
//                               'Aurum',
//                               textAlign: TextAlign.center,
//                               style: GoogleFonts.cormorant(
//                                 fontSize: 78,
//                                 fontWeight: FontWeight.w500,
//                                 letterSpacing: 8,
//                                 color: isDark
//                                     ? Color(0xFFE5E5E5)
//                                     : Color(0xFF1A1A1A),
//                               ),
//                             ),

//                             const SizedBox(height: 10),

//                             Text(
//                               'Where Legacies Begin',
//                               style: GoogleFonts.cormorant(
//                                 fontSize: 22,
//                                 fontStyle: FontStyle.italic,
//                                 color: isDark
//                                     ? Color(0xFF999999)
//                                     : Color(0xFF666666),
//                               ),
//                             ),

//                             const SizedBox(height: 28),

//                             SizedBox(
//                               width: 420,
//                               child: OutlinedButton(
//                                 // onPressed: () {},

//                               onPressed: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(builder: (context) => const AurumLoginPage()),
//                                 );
//                               },


                                

//                                 style: OutlinedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 24,
//                                     vertical: 12,
//                                   ),
//                                   side: BorderSide(color: gold, width: 1.6),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(30),
//                                   ),
//                                   foregroundColor: gold,
//                                   backgroundColor: Colors.transparent,
//                                 ),
//                                 child: Text(
//                                   'Enter',
//                                   style: GoogleFonts.inter(
//                                     fontSize: 22,
//                                     letterSpacing: 8,
//                                     color: gold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       SizedBox(
//                         height: 80,
//                         child: Center(
//                           child: Text(
//                             '© 2024 Aurum. All Rights Reserved. For the Discerning Few.',
//                             textAlign: TextAlign.center,
//                             style: GoogleFonts.inter(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w300,
//                               color: isDark
//                                   ? Color(0xFF999999).withOpacity(0.75)
//                                   : Color(0xFF666666).withOpacity(0.75),
//                               letterSpacing: 2,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

// class NavLink extends StatelessWidget {
//   final String text;
//   final bool isDark;
//   final double fontSize;

//   const NavLink({
//     required this.text,
//     required this.isDark,
//     required this.fontSize,
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Text(
//       text.toUpperCase(),
//       style: GoogleFonts.inter(
//         fontSize: fontSize,
//         fontWeight: FontWeight.w300,
//         letterSpacing: 2,
//         color: isDark ? Color(0xFF999999) : Color(0xFF666666),
//       ),
//     );
//   }
// }

// /// ORNAMENT LINES / CORNER LINES
// class BackgroundOrnamentPainter extends CustomPainter {
//   final bool isDark;
//   BackgroundOrnamentPainter({required this.isDark});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = isDark
//           ? Color(0xFFB89B2E).withOpacity(0.18)
//           : Color(0xFFDCB767).withOpacity(0.18)
//       ..strokeWidth = 1.5;

//     final ornamentMargin = size.shortestSide * 0.08;
//     final cornerLen = size.shortestSide * 0.05;

//     canvas.drawLine(
//       Offset(size.width / 2, ornamentMargin),
//       Offset(size.width / 2, size.height - ornamentMargin),
//       paint,
//     );

//     canvas.drawLine(
//       Offset(ornamentMargin, ornamentMargin),
//       Offset(ornamentMargin + cornerLen, ornamentMargin),
//       paint,
//     );
//     canvas.drawLine(
//       Offset(ornamentMargin, ornamentMargin),
//       Offset(ornamentMargin, ornamentMargin + cornerLen),
//       paint,
//     );

//     canvas.drawLine(
//       Offset(size.width - ornamentMargin, ornamentMargin),
//       Offset(size.width - ornamentMargin - cornerLen, ornamentMargin),
//       paint,
//     );
//     canvas.drawLine(
//       Offset(size.width - ornamentMargin, ornamentMargin),
//       Offset(size.width - ornamentMargin, ornamentMargin + cornerLen),
//       paint,
//     );

//     canvas.drawLine(
//       Offset(ornamentMargin, size.height - ornamentMargin),
//       Offset(ornamentMargin + cornerLen, size.height - ornamentMargin),
//       paint,
//     );
//     canvas.drawLine(
//       Offset(ornamentMargin, size.height - ornamentMargin),
//       Offset(ornamentMargin, size.height - ornamentMargin - cornerLen),
//       paint,
//     );

//     canvas.drawLine(
//       Offset(size.width - ornamentMargin, size.height - ornamentMargin),
//       Offset(size.width - ornamentMargin - cornerLen, size.height - ornamentMargin),
//       paint,
//     );
//     canvas.drawLine(
//       Offset(size.width - ornamentMargin, size.height - ornamentMargin),
//       Offset(size.width - ornamentMargin, size.height - ornamentMargin - cornerLen),
//       paint,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant BackgroundOrnamentPainter oldDelegate) {
//     return oldDelegate.isDark != isDark;
//   }
// }

// /// GOLD LOGO SVG
// const String _logoSvgString = '''
// <svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
//   <defs>
//     <linearGradient gradientUnits="userSpaceOnUse" id="logoGrad" x1="32" x2="32" y1="0" y2="64">
//       <stop offset="0%" stop-color="#E5CA8B"/>
//       <stop offset="100%" stop-color="#B89B2E"/>
//     </linearGradient>
//   </defs>
//   <path d="M49.3333 64C45.6667 64 42.5556 57.1429 40.8889 49.1429C39.2222 57.1429 36.1111 64 32.4444 64C28.7778 64 25.6667 57.1429 24 49.1429C22.3333 57.1429 19.2222 64 15.5556 64C10.2222 64 5.33333 50.2857 5.33333 32C5.33333 13.7143 10.2222 0 15.5556 0C19.2222 0 22.3333 6.85714 24 14.8571C25.6667 6.85714 28.7778 0 32.4444 0C36.1111 0 39.2222 6.85714 40.8889 14.8571C42.5556 6.85714 45.6667 0 49.3333 0C54.6667 0 59.5556 13.7143 59.5556 32C59.5556 50.2857 54.6667 64 49.3333 64Z" fill="url(#logoGrad)"/>
// </svg>
// ''';


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../auth/login_page.dart';

/// DESIGN CANVAS SETTINGS
const double designWidth = 1366;
const double designHeight = 768;

class AurumHomePage extends StatelessWidget {
  const AurumHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const gold = Color(0xFFB89B2E);

    return Scaffold(
      body: Stack(
        children: [
          // Background ornament
          Positioned.fill(
            child: CustomPaint(
              painter: BackgroundOrnamentPainter(isDark: isDark),
            ),
          ),

          // Centered design canvas
          Center(
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.center,
              child: SizedBox(
                width: designWidth,
                height: designHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 68.0,
                    vertical: 24.0,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 80),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 1,
                              height: 64,
                              child: ColoredBox(color: Colors.transparent),
                            ),

                            // Logo
                            SizedBox(
                              width: 180,
                              height: 180,
                              child: SvgPicture.string(
                                _logoSvgString,
                                fit: BoxFit.contain,
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Brand title
                            Text(
                              'Aurum',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cormorant(
                                fontSize: 78,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 8,
                                color: isDark
                                    ? const Color(0xFFE5E5E5)
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Subtitle
                            Text(
                              'Where Legacies Begin',
                              style: GoogleFonts.cormorant(
                                fontSize: 22,
                                fontStyle: FontStyle.italic,
                                color: isDark
                                    ? const Color(0xFF999999)
                                    : const Color(0xFF666666),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // ENTER button → go to login page
                            SizedBox(
                              width: 420,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AurumLoginPage(),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  side: const BorderSide(
                                      color: gold, width: 1.6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  foregroundColor: gold,
                                  backgroundColor: Colors.transparent,
                                ),
                                child: Text(
                                  'Enter',
                                  style: GoogleFonts.inter(
                                    fontSize: 22,
                                    letterSpacing: 8,
                                    color: gold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Footer
                      SizedBox(
                        height: 80,
                        child: Center(
                          child: Text(
                            '© 2024 Aurum. All Rights Reserved. For the Discerning Few.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w300,
                              color: isDark
                                  ? const Color(0xFF999999).withOpacity(0.75)
                                  : const Color(0xFF666666).withOpacity(0.75),
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class NavLink extends StatelessWidget {
  final String text;
  final bool isDark;
  final double fontSize;

  const NavLink({
    required this.text,
    required this.isDark,
    required this.fontSize,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: FontWeight.w300,
        letterSpacing: 2,
        color: isDark ? const Color(0xFF999999) : const Color(0xFF666666),
      ),
    );
  }
}

/// ORNAMENT LINES / CORNER LINES
class BackgroundOrnamentPainter extends CustomPainter {
  final bool isDark;
  BackgroundOrnamentPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? const Color(0xFFB89B2E).withOpacity(0.18)
          : const Color(0xFFDCB767).withOpacity(0.18)
      ..strokeWidth = 1.5;

    final ornamentMargin = size.shortestSide * 0.08;
    final cornerLen = size.shortestSide * 0.05;

    // Center vertical line
    canvas.drawLine(
      Offset(size.width / 2, ornamentMargin),
      Offset(size.width / 2, size.height - ornamentMargin),
      paint,
    );

    // Top-left
    canvas.drawLine(
      Offset(ornamentMargin, ornamentMargin),
      Offset(ornamentMargin + cornerLen, ornamentMargin),
      paint,
    );
    canvas.drawLine(
      Offset(ornamentMargin, ornamentMargin),
      Offset(ornamentMargin, ornamentMargin + cornerLen),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - ornamentMargin, ornamentMargin),
      Offset(size.width - ornamentMargin - cornerLen, ornamentMargin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - ornamentMargin, ornamentMargin),
      Offset(size.width - ornamentMargin, ornamentMargin + cornerLen),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(ornamentMargin, size.height - ornamentMargin),
      Offset(ornamentMargin + cornerLen, size.height - ornamentMargin),
      paint,
    );
    canvas.drawLine(
      Offset(ornamentMargin, size.height - ornamentMargin),
      Offset(ornamentMargin, size.height - ornamentMargin - cornerLen),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - ornamentMargin, size.height - ornamentMargin),
      Offset(size.width - ornamentMargin - cornerLen, size.height - ornamentMargin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - ornamentMargin, size.height - ornamentMargin),
      Offset(size.width - ornamentMargin, size.height - ornamentMargin - cornerLen),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant BackgroundOrnamentPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

/// GOLD LOGO SVG
const String _logoSvgString = '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient gradientUnits="userSpaceOnUse" id="logoGrad" x1="32" x2="32" y1="0" y2="64">
      <stop offset="0%" stop-color="#E5CA8B"/>
      <stop offset="100%" stop-color="#B89B2E"/>
    </linearGradient>
  </defs>
  <path d="M49.3333 64C45.6667 64 42.5556 57.1429 40.8889 49.1429C39.2222 57.1429 36.1111 64 32.4444 64C28.7778 64 25.6667 57.1429 24 49.1429C22.3333 57.1429 19.2222 64 15.5556 64C10.2222 64 5.33333 50.2857 5.33333 32C5.33333 13.7143 10.2222 0 15.5556 0C19.2222 0 22.3333 6.85714 24 14.8571C25.6667 6.85714 28.7778 0 32.4444 0C36.1111 0 39.2222 6.85714 40.8889 14.8571C42.5556 6.85714 45.6667 0 49.3333 0C54.6667 0 59.5556 13.7143 59.5556 32C59.5556 50.2857 54.6667 64 49.3333 64Z" fill="url(#logoGrad)"/>
</svg>
''';
