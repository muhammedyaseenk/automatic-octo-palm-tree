import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'match_making/routes.dart';

void main() {
  runApp(const AurumApp());
}

class AurumApp extends StatelessWidget {
  const AurumApp({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFFB48C4C);
    final backgroundLight = const Color(0xFFFCFCFC);
    final backgroundDark = const Color(0xFF1A1A1A);
    final textPrimaryLight = const Color(0xFF1A1A1A);
    final textPrimaryDark = const Color(0xFFFCFCFC);
    final textSecondaryLight = const Color(0xFF666666);
    final textSecondaryDark = const Color(0xFF999999);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurum',

      // THEME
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

      // ROUTES
      initialRoute: '/review', // Testing review page - change back to '/' for production
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}











// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'match_making/landing_pages/intr_page.dart';

// void main() {
//   runApp(const AurumApp());
// }

// class AurumApp extends StatelessWidget {
//   const AurumApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     const gold = Color(0xFFB89B2E);

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Aurum - Where Legacies Begin',

//       // Light theme – matches your intro mockup
//       theme: ThemeData(
//         brightness: Brightness.light,
//         primaryColor: gold,
//         scaffoldBackgroundColor: Colors.white,
//         textTheme: GoogleFonts.interTextTheme(
//           ThemeData.light().textTheme.apply(
//                 bodyColor: const Color(0xFF1A1A1A),
//                 displayColor: const Color(0xFF1A1A1A),
//               ),
//         ),
//       ),

//       // Always use light theme for now
//       themeMode: ThemeMode.light,

//       home: const AurumHomePage(),
//     );
//   }
// }
