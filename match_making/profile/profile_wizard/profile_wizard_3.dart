import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum Interests',
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      themeMode: ThemeMode.system,
      home: const InterestsScreen(),
    );
  }
}

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  // Sections and their items
  final Map<String, List<String>> sections = {
    "Creative Pursuits": [
      "Photography",
      "Painting",
      "Playing an Instrument",
      "Writing",
    ],
    "Sports & Fitness": [
      "Tennis",
      "Skiing",
      "Yoga",
      "Sailing",
      "Marathon Running",
    ],
    "Culture & Intellect": [
      "Art Galleries",
      "Reading",
      "Philosophy",
      "Classical Music",
      "Theatre",
    ],
    "Travel & Lifestyle": [
      "International Travel",
      "Fine Dining",
      "Wine Tasting",
      "Volunteering",
    ],
  };

  // Track user selections
  final Map<String, Set<String>> userSelections = {};

  // Maximum number of selections
  final int maxSelections = 10;

  @override
  void initState() {
    super.initState();
    // Initialize empty sets for each section
    for (var key in sections.keys) {
      userSelections[key] = {};
    }
  }

  // Toggle selection
  void toggleSelection(String section, String item) {
    setState(() {
      if (userSelections[section]!.contains(item)) {
        userSelections[section]!.remove(item);
      } else {
        // Prevent exceeding max selection
        int totalSelected = userSelections.values.fold<int>(
          0,
          (sum, set) => sum + set.length,
        );
        if (totalSelected < maxSelections) {
          userSelections[section]!.add(item);
        }
      }
    });
  }

  int totalSelected() {
    return userSelections.values.fold<int>(0, (sum, set) => sum + set.length);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final double screenWidth = MediaQuery.of(context).size.width;

    const primaryColor = Color(0xFFD4AF37);
    const backgroundLight = Color(0xFFFFFFFF);
    const backgroundDark = Color(0xFF181818);
    const contentLight = Color(0xFF222222);
    const contentDark = Color(0xFFE0E0E0);
    const subtleLight = Color(0xFFF0F0F0);
    const subtleDark = Color(0xFF2A2A2A);

    // Responsive font size for the main title
    double titleFontSize = screenWidth < 600 ? 28 : 34;
    // Responsive font size for the description
    double descriptionFontSize = screenWidth < 600 ? 12 : 14;
    // Responsive font size for section titles
    double sectionTitleFontSize = screenWidth < 600 ? 14 : 16;
    // Responsive padding for the content
    double horizontalPadding = screenWidth < 600 ? 12 : 20;

    return Scaffold(
      backgroundColor: isDark ? backgroundDark : backgroundLight,
      body: Center(
        child: SingleChildScrollView(
          // Vertical padding for the scrollable content
          padding: const EdgeInsets.symmetric(vertical: 24), // Reduced
          child: ConstrainedBox(
            // Constrain the maximum width of the content area
            constraints: const BoxConstraints(
              maxWidth: 900, // Allows content to stretch up to 900px on large screens
            ),
            child: Padding(
              // Apply horizontal padding within the constrained content area
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Progress Bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Step 3 of 5",
                        style: GoogleFonts.poppins(
                          fontSize: 12, // Reduced
                          color: isDark ? contentDark : contentLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6), // Reduced
                      ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          height: 6,
                          color: isDark ? subtleDark : subtleLight,
                          child: Row(
                            children: [
                              Expanded(
                                flex: (totalSelected() * 10).clamp(0, 100),
                                child: Container(color: primaryColor),
                              ),
                              Expanded(
                                flex: (100 - (totalSelected() * 10)).clamp(
                                  0,
                                  100,
                                ),
                                child: const SizedBox(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24), // Reduced

                  // Page Heading
                  Text(
                    "Share Your Passions",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: isDark ? contentDark : contentLight,
                    ),
                  ),
                  const SizedBox(height: 8), // Reduced
                  Text(
                    "Select up to 10 interests that best represent you. This helps us find your ideal partner.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: descriptionFontSize,
                      color:
                          (isDark ? contentDark : contentLight).withOpacity(
                        0.7,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18), // Reduced

                  // Selection count
                  Text(
                    "${totalSelected()}/$maxSelections Selected",
                    style: GoogleFonts.poppins(
                      fontSize: 12, // Reduced
                      color:
                          (isDark ? contentDark : contentLight).withOpacity(
                        0.7,
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 18), // Reduced

                  // Sections
                  ...sections.entries.map<Widget>((entry) {
                    final sectionName = entry.key;
                    final items = entry.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Section Title with dividers
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: isDark ? subtleDark : subtleLight,
                                thickness: 1,
                              ),
                            ),
                            const SizedBox(width: 6), // Reduced
                            // Ensure the Text widget takes only available space
                            Expanded(
                              flex: 2, // Give the text more flex relative to dividers
                              child: Text(
                                sectionName,
                                textAlign: TextAlign
                                    .center, // Center text when it wraps or is short
                                overflow: TextOverflow
                                    .ellipsis, // Prevent visual overflow with ellipsis
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: sectionTitleFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? contentDark : contentLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6), // Reduced
                            Expanded(
                              child: Divider(
                                color: isDark ? subtleDark : subtleLight,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8), // Reduced

                        // Items
                        Wrap(
                          spacing: 6, // Reduced
                          runSpacing: 6, // Reduced
                          alignment: WrapAlignment.center,
                          children: items.map<Widget>((item) {
                            final selected =
                                userSelections[sectionName]!.contains(item);
                            return GestureDetector(
                              onTap: () => toggleSelection(sectionName, item),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10, // Reduced
                                  vertical: 6, // Reduced
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? primaryColor
                                      : (isDark ? subtleDark : subtleLight),
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: selected
                                        ? primaryColor
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Text(
                                  item,
                                  style: GoogleFonts.poppins(
                                    color:
                                        selected ? Colors.white : contentLight,
                                    fontSize: 12, // Reduced
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 12), // Reduced
                      ],
                    );
                  }).toList(),

                  const SizedBox(height: 24), // Reduced

                  // Navigation Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10), // Reduced
                            side: BorderSide(
                              color: isDark ? subtleDark : subtleLight,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          onPressed: () {},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.arrow_back, size: 18), // Reduced icon size slightly
                              SizedBox(width: 4), // Reduced
                              Text("Back", style: TextStyle(fontSize: 14)), // Reduced font size
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10), // Reduced
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10), // Reduced
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          onPressed: () {},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text("Next", style: TextStyle(fontSize: 14)), // Reduced font size
                              SizedBox(width: 4), // Reduced
                              Icon(Icons.arrow_forward, size: 18), // Reduced icon size slightly
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}