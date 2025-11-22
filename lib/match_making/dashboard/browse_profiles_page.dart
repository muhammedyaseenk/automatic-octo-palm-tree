import 'package:flutter/material.dart';

// IMPORTANT: Import your existing Profile + ProfileCard
import '../profile/user_info_cards.dart';

class BrowseProfilesPage extends StatelessWidget {
  const BrowseProfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      appBar: AppBar(
        title: const Text("Browse Profiles"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          double cardWidth;

          if (constraints.maxWidth >= 1200) {
            cardWidth = 420;
          } else if (constraints.maxWidth >= 800) {
            cardWidth = 360;
          } else {
            cardWidth = constraints.maxWidth * 0.9;
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,

                /// USE YOUR AUTO-GENERATED 20 DEMO PROFILES
                children: demoProfiles
                    .map(
                      (p) => SizedBox(
                        width: cardWidth,
                        child: ProfileCard(profile: p),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
