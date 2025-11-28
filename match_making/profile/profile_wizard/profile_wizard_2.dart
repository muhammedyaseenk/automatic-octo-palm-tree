import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// The main function is the entry point of any Flutter application.
void main() {
  runApp(const MyApp());
}

// MyApp is a root widget that sets up the Material Design app.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum Biography',
      theme: ThemeData(
        brightness: Brightness.light, // Default light theme
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark, // Default dark theme
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system, // Uses the system's theme preference
      home: const AboutMeScreen(), // The screen you defined in the original code
    );
  }
}

class AboutMeScreen extends StatefulWidget {
  const AboutMeScreen({super.key});

  @override
  State<AboutMeScreen> createState() => _AboutMeScreenState();
}

class _AboutMeScreenState extends State<AboutMeScreen> {
  final TextEditingController _bioController = TextEditingController();
  final int maxChars = 1500;

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // COLORS from your Tailwind config
    const primary = Color(0xFFC9B07A);
    const backgroundLight = Color(0xFFFFFFFF);
    const backgroundDark = Color(0xFF181818);
    const contentLight = Color(0xFF212121);
    const contentDark = Color(0xFFE0E0E0);
    const subtleLight = Color(0xFFF5F5F5);
    const subtleDark = Color(0xFF2A2A2A);
    const borderLight = Color(0xFFE0E0E0);
    const borderDark = Color(0xFF424242);
    const placeholderLight = Color(0xFF757575);
    const placeholderDark = Color(0xFF9E9E9E);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? backgroundDark : backgroundLight,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Padding(
            // Removed vertical padding here to allow SingleChildScrollView to get unbounded height
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Added SizedBox for top vertical padding
                  const SizedBox(height: 40),

                  // HEADER
                  Text(
                    "Aurum",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // PROGRESS BAR
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Step 3 of 5",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: isDark ? contentDark : contentLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          height: 6,
                          color: isDark ? borderDark : borderLight,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 60,
                                child: Container(color: primary),
                              ),
                              const Expanded(flex: 40, child: SizedBox()),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // TITLE
                  Text(
                    "Your Biography",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      color: isDark ? contentDark : contentLight,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // BODY TEXT
                  Text(
                    "What makes you, you? Describe what you're passionate "
                    "about and what you're looking for in a partner.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      color: (isDark ? contentDark : contentLight).withOpacity(
                        .7,
                      ),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ORNAMENTAL DIVIDER
                  Container(
                    width: 90,
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          primary.withOpacity(.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // TEXTAREA
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextField(
                        controller: _bioController,
                        maxLength: maxChars,
                        maxLines: 8,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          color: isDark ? contentDark : contentLight,
                        ),
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: "Start writing here...",
                          hintStyle: GoogleFonts.plusJakartaSans(
                            color: isDark ? placeholderDark : placeholderLight,
                          ),
                          filled: true,
                          fillColor: isDark ? subtleDark : backgroundLight,
                          contentPadding: const EdgeInsets.all(16),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: isDark ? borderDark : borderLight,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: primary,
                              width: 1.8,
                            ),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "${_bioController.text.length} / $maxChars",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: (isDark ? contentDark : contentLight)
                              .withOpacity(.6),
                        ),
                      ),
                    ],
                  ),

                  // Removed the Spacer, as it causes issues in SingleChildScrollView
                  // It was intended to push buttons to the bottom, but in a scrollable context,
                  // the buttons should typically scroll with the content.

                  const SizedBox(height: 40), // Add some space before buttons

                  // BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: isDark ? borderDark : borderLight,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            backgroundColor: isDark
                                ? subtleDark
                                : backgroundLight,
                          ),
                          onPressed: () {},
                          child: Text(
                            "Back",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: isDark ? contentDark : contentLight,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            "Next",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: isDark ? backgroundDark : backgroundLight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Modified the last SizedBox for bottom vertical padding
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}