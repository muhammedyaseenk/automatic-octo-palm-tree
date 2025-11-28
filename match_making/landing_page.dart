import 'package:flutter/material.dart';

void main() => runApp(AurumApp());

class AurumApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurum - Elite Matchmaking',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFC8B59A), // Muted Gold/Tan
        scaffoldBackgroundColor: const Color(0xFFFDFBF8), // Creamy off-white
        fontFamily: 'Karla',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFC8B59A),
        scaffoldBackgroundColor: const Color(0xFF1F1D1A),
        fontFamily: 'Karla',
      ),
      home: const AurumHomePage(),
    );
  }
}

class AurumHomePage extends StatelessWidget {
  const AurumHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Use LayoutBuilder to get definite constraints and avoid unconstrained children
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth;
          // final height = constraints.maxHeight; // `height` is not used directly, only `constraints.maxHeight` implicitly

          // base design width for scaling
          const baseWidth = 390.0;
          final scale = (width / baseWidth).clamp(0.7, 1.6);

          final primary = Theme.of(context).primaryColor;
          final textColor = Theme.of(context).brightness == Brightness.light
              ? const Color(0xFF3D3A36)
              : const Color(0xFFEAE3D9);

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0 * scale, vertical: 14.0 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                SizedBox(height: 6 * scale),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Sign in
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Sign In',
                        style: TextStyle(
                          color: primary,
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),

                    // Center area - use Expanded to center content but avoid nested unconstrained widgets
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ornament + Title stacked
                          SizedBox(height: 2 * scale),
                          SizedBox(
                            width: 36 * scale,
                            height: 36 * scale,
                            child: CustomPaint(
                              painter: OrnamentPainter(color: primary),
                            ),
                          ),
                          SizedBox(height: 6 * scale),
                          Text(
                            'AURUM',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontSize: 18 * scale,
                              letterSpacing: 6,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Menu button
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.menu, size: 26 * scale, color: primary),
                      label: Text(
                        'Menu',
                        style: TextStyle(color: primary, fontSize: 12 * scale, letterSpacing: 1.2),
                      ),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(48 * scale, 32 * scale)),
                    ),
                  ],
                ),

                // Main content
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 900),
                      // FIX: Wrap the inner Column with SingleChildScrollView.
                      // The content within this Column (hero text, button) can sometimes exceed
                      // the vertical space provided by its Expanded parent, leading to overflow.
                      // SingleChildScrollView allows the content to scroll if it's too tall.
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // Allow Column to size itself to its children's natural size within the scroll view
                          children: [
                            // Hero row with optional side ornaments
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (width > 420) ...[
                                  SizedBox(
                                    width: 36 * scale,
                                    height: 36 * scale,
                                    child: CustomPaint(painter: OrnamentPainter(color: primary)),
                                  ),
                                  SizedBox(width: 12 * scale),
                                ],

                                // Text block - wrap in Flexible to get a definite width inside the Row
                                Flexible(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        // Fix: Changed to a single line string with newline character
                                        'Destiny Awaits\nElevate Your Search',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontSize: (width > 600) ? 48 * scale : 32 * scale,
                                          letterSpacing: 6,
                                          height: 1.05,
                                          fontWeight: FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                      SizedBox(height: 12 * scale),
                                      Text(
                                        'Where exclusivity meets everlasting love.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14 * scale,
                                          height: 1.4,
                                          color: textColor.withOpacity(0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (width > 420) ...[
                                  SizedBox(width: 12 * scale),
                                  SizedBox(
                                    width: 36 * scale,
                                    height: 36 * scale,
                                    child: CustomPaint(painter: OrnamentPainter(color: primary)),
                                  ),
                                ],
                              ],
                            ),

                            SizedBox(height: 28 * scale),

                            // CTA - use OutlinedButton to match bordered look; avoid transparent backgrounds which sometimes confuse semantics
                            OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: primary, width: 1.5 * scale),
                                shape: const StadiumBorder(),
                                padding: EdgeInsets.symmetric(horizontal: 36 * scale, vertical: 14 * scale),
                              ),
                              child: Text(
                                'Discover Your Elite Match',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontSize: 14 * scale,
                                  letterSpacing: 2.2,
                                  fontWeight: FontWeight.w500,
                                  color: primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Footer ornament
                SizedBox(
                  height: 48 * scale,
                  child: Center(
                    child: SizedBox(
                      width: 44 * scale,
                      height: 36 * scale,
                      child: CustomPaint(painter: FooterOrnamentPainter(color: primary)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class OrnamentPainter extends CustomPainter {
  final Color color;
  OrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, 0);
    path.lineTo(w * 0.62, h * 0.4);
    path.lineTo(w, h * 0.5);
    path.lineTo(w * 0.62, h * 0.6);
    path.lineTo(w * 0.5, h);
    path.lineTo(w * 0.38, h * 0.6);
    path.lineTo(0, h * 0.5);
    path.lineTo(w * 0.38, h * 0.4);
    path.close();

    final inner = Path();
    inner.moveTo(w * 0.5, h * 0.25);
    inner.lineTo(w * 0.55, h * 0.45);
    inner.lineTo(w * 0.75, h * 0.5);
    inner.lineTo(w * 0.55, h * 0.55);
    inner.lineTo(w * 0.5, h * 0.75);
    inner.lineTo(w * 0.45, h * 0.55);
    inner.lineTo(w * 0.25, h * 0.5);
    inner.lineTo(w * 0.45, h * 0.45);
    inner.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(inner, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FooterOrnamentPainter extends CustomPainter {
  final Color color;
  FooterOrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, 0);
    path.lineTo(w, h * 0.5);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.5);
    path.close();

    final inner = Path();
    inner.moveTo(w * 0.5, h * 0.22);
    inner.lineTo(w * 0.168, h * 0.5);
    inner.lineTo(w * 0.5, h * 0.778);
    inner.lineTo(w * 0.832, h * 0.5);
    inner.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(inner, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/*
Fix summary:
- Wrapped the Column inside the main Expanded widget with a SingleChildScrollView.
  This allows the content (hero text and CTA button) to extend beyond the available
  vertical space provided by the Expanded widget, enabling scrolling when needed,
  thus preventing the RenderFlex overflow.
- Replaced unconstrained widgets with a LayoutBuilder + ConstrainedBox to ensure children always have definite constraints.
- Removed FittedBox/FractionallySizedOverflowBox usage and other patterns that can produce 'BoxConstraints forces an infinite width' when nested improperly.
- Used Flexible and ConstrainedBox (maxWidth) where appropriate to avoid RenderBox never laid out exceptions.
- Kept visuals and sizes responsive via a safe scale factor clamped to reasonable bounds.

Notes:
- Add the CormorantGaramond and Karla fonts to pubspec.yaml if you want exact typography.
- This file intentionally avoids Containers for layout and uses SizedBox/ConstrainedBox/Padding and CustomPaint.
*/