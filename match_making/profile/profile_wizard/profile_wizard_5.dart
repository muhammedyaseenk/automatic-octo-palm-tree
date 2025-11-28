import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum - Preferences',
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        fontFamily: 'Lato',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: 'Lato',
      ),
      themeMode: ThemeMode.system,
      home: const PreferencesScreen(),
    );
  }
}

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  String genderPreference = "Women";
  double ageStart = 30;
  double ageEnd = 45;
  double locationRadius = 50;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final primary = const Color(0xFFB48F4C);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Text(
                        "Your Preferences",
                        style: TextStyle(
                          fontSize: isMobile ? 28 : 36,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          fontFamily: 'Cormorant Garamond',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        "Set the criteria for your ideal partner. These can be adjusted at any time.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          color: textColor.withOpacity(0.7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Progress
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Step 3 of 4",
                            style: TextStyle(
                              fontSize: isMobile ? 12 : 14,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              Container(
                                width: constraints.maxWidth * 0.75,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Gender Selection
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "I am interested in...",
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'Cormorant Garamond',
                          ),
                        ),
                        const SizedBox(height: 12),
                        isMobile
                            ? Column(
                                children: ["Men", "Women", "Everyone"].map((
                                  gender,
                                ) {
                                  final isSelected = genderPreference == gender;
                                  return GestureDetector(
                                    onTap: () => setState(
                                      () => genderPreference = gender,
                                    ),
                                    child: Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? primary
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(50),
                                        border: Border.all(
                                          color: isSelected
                                              ? primary
                                              : Colors.grey,
                                          width: 1.5,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        gender,
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : textColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              )
                            : Row(
                                children: ["Men", "Women", "Everyone"].map((
                                  gender,
                                ) {
                                  final isSelected = genderPreference == gender;
                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => genderPreference = gender,
                                      ),
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? primary
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            50,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? primary
                                                : Colors.grey,
                                            width: 1.5,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          gender,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : textColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Age Range Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Age Range",
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'Cormorant Garamond',
                          ),
                        ),
                        const SizedBox(height: 12),
                        RangeSlider(
                          min: 18,
                          max: 100,
                          divisions: 82,
                          values: RangeValues(ageStart, ageEnd),
                          labels: RangeLabels(
                            "${ageStart.toInt()}",
                            "${ageEnd.toInt()}",
                          ),
                          activeColor: primary,
                          inactiveColor: Colors.grey.shade300,
                          onChanged: (values) {
                            setState(() {
                              ageStart = values.start;
                              ageEnd = values.end;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Location Radius Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Location Radius (miles)",
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'Cormorant Garamond',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Slider(
                          min: 1,
                          max: 100,
                          divisions: 99,
                          value: locationRadius,
                          label: "${locationRadius.toInt()} miles",
                          activeColor: primary,
                          inactiveColor: Colors.grey.shade300,
                          onChanged: (value) {
                            setState(() {
                              locationRadius = value;
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Navigation Buttons
                    isMobile
                        ? Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.grey),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                  ),
                                  child: const Text("Back"),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                  ),
                                  child: const Text("Next"),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.grey),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                  ),
                                  child: const Text("Back"),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                  ),
                                  child: const Text("Next"),
                                ),
                              ),
                            ],
                          ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
