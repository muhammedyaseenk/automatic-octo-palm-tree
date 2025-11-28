import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum - Review Your Profile',
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      themeMode: ThemeMode.system,
      home: const ReviewProfileScreen(),
    );
  }
}

class ReviewProfileScreen extends StatelessWidget {
  const ReviewProfileScreen({super.key});

  final profileData = const {
    'Name': 'Alexandra Chen',
    'Age': '29',
    'Location': 'New York, NY',
    'Occupation': 'Art Curator',
    'Education': 'M.A. in Art History, Columbia University',
  };

  final photos = const [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuB332TsD28u4QpbNVyr19EzA1uHso1hKcpodHU-DBEGWlG4uLhguX9J230WJwFBA5bl-goTgAkj6qFJkAOJGlIKKhjVDzvlKqYBVOUUJiW6LkAZPJG6c2K4Gh4qP8k1LCZEg7qfgQZ1Ex_6knDjeyx-6i8K7qnTD7C0XFOH21t1Z3s-tqTLDGEMcTecg-ELZNQbZQgJyTQT3yz9MkYpE4WgMn2zeaVK5U3I5EsxfIPhbjp7CyVV0L_RZ_FkIgLQT9SR8PlpZvmuzA',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuDMBfxnlBWSXmU7hgYHClsDqCdK2HE0unIMfOF29vefJ8QZypOY3WetT512WlAFptGhJy1ZQCgqp5Pvhw9M697gtM1f6b8UgVMs1hT1DSBHoSGIGC8XS7k-RduhJ0anJ0ReQClBxQvuowPwGYXDF71GowMdmF3Gh_2YqIsPp3oJrPdOyMSbzzFiNhbBTPyA-GSoBYJcRZkeLVz6E3lk_Grq8lw9PiWyZmOmKOC8SjsdgmCZkFGansXSi5b6Diq128ZFhu6wKehVag',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuACVzK6HKvIE-fi2rKiFR4QERmIm7tiR5gPYW93-0fmXSgbvb2PUPmyUvUkj3BLH2cslkrefu1GYdbUvqIHaawDQ0yC9WjePQr-LB9QCButL_KogBV8oKEDzy-_k6of-GtoCfrU_-XRo9H3-DEyGsx5sZu9paaG537RcC3g4KJsGK3_R2wH_Udz3mwAt8byIAsRikW8bp9ZJieSJX61jZPKkxnOluuw-pM1hlBqdaGzQI5xjIrdAdyYSfEdMcaaOU5qzD4IHCgbUg',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuDj2dWpzaDYFEHFHY_PF_xNiy5QUtE5M28hIjRU6DWz18tDMdt8QNwQjqqTn4gSWabMiPE2SsnDxPxaeEolEJvma7C4DNlmmuUa3jsB-RMjE6aGBaFiDtm9voaMxaBZU72QyFdyriXIVRdnZRwZNIyj1A2H1cZ7RWi0AMdBM82a6GJrnU5C8-r-ufIIFkng04zBmU1NHb9_fNeA9ZsTTOZvoHuBmmnS1sGzeHjOtpJ0RHfS4a-JARASFPrPklqIqbWsFcbOi1WmDQ',
  ];

  final prompts = const {
    'The best way to get to know me is...':
        '...through a shared appreciation for the arts, a long walk with no destination, and a conversation that lasts for hours.',
    "I'm looking for...":
        '...a partner who is passionate, intellectually curious, and kind. Someone who appreciates both quiet moments and grand adventures.',
  };

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final maxWidth = width > 900 ? 900.0 : width - 32;

    final textColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[100]!
        : Colors.grey[900]!;
    final subtleTextColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[400]!
        : Colors.grey[600]!;

    final fontSizeTitle = width < 900 ? 20.0 : 32.0;
    final fontSizeSection = width < 900 ? 16.0 : 24.0;
    final fontSizeLabel = width < 900 ? 12.0 : 14.0;
    final fontSizeValue = width < 900 ? 12.0 : 14.0;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Text(
                      "Confirm Your Profile",
                      style: TextStyle(
                        fontFamily: 'Cormorant Garamond',
                        fontSize: fontSizeTitle,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      "Please review your information one last time before creating your profile. This is how you'll appear to potential matches.",
                      style: TextStyle(
                        fontSize: fontSizeLabel,
                        color: subtleTextColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Core Information
                  _buildSectionHeader(
                    context,
                    "Core Information",
                    fontSizeSection,
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: profileData.entries
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    e.key,
                                    style: TextStyle(
                                      color: subtleTextColor,
                                      fontSize: fontSizeLabel,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    e.value,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: fontSizeValue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 24),

                  // Photos
                  _buildSectionHeader(context, "Photos", fontSizeSection),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: photos.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile ? 2 : 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3 / 4,
                    ),
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(photos[index], fit: BoxFit.cover),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Prompts
                  _buildSectionHeader(context, "My Story", fontSizeSection),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: prompts.entries
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.key,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: fontSizeLabel,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  e.value,
                                  style: TextStyle(
                                    fontSize: fontSizeValue,
                                    color: subtleTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  isMobile
                      ? Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: textColor,
                                  side: BorderSide(color: subtleTextColor),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                ),
                                child: const Text("Back"),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFB89B72),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                ),
                                child: const Text("Confirm Profile"),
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
                                  foregroundColor: textColor,
                                  side: BorderSide(color: subtleTextColor),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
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
                                  backgroundColor: const Color(0xFFB89B72),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                ),
                                child: const Text("Confirm Profile"),
                              ),
                            ),
                          ]
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    double fontSize,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Cormorant Garamond',
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
