import 'package:flutter/material.dart';

void main() => runApp(MatchmakingMenuApp());

class MatchmakingMenuApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matchmaking Menu',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: Colors.amber[700],
        scaffoldBackgroundColor: const Color(0xFFFFF8E1),
        fontFamily: 'Cormorant Garamond',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.amber[500],
        scaffoldBackgroundColor: Colors.grey[900],
        fontFamily: 'Cormorant Garamond',
      ),
      home: MatchmakingMenuPage(),
    );
  }
}

class MatchmakingMenuPage extends StatelessWidget {
  final bool isDialog;
  
  MatchmakingMenuPage({super.key, this.isDialog = false});

  final List<MenuItem> menuItems = [
    MenuItem(
      Icons.handshake,
      'Request Private Introduction',
      'Request a private, moderated introduction',
    ),
    MenuItem(
      Icons.lock,
      'Request Profile Dossier',
      'Receive an elite background summary',
    ),
    MenuItem(
      Icons.groups,
      'Ask for Expert Compatibility Evaluation',
      'Get a personal compatibility assessment',
    ),
    MenuItem(
      Icons.description,
      'Generate Family Presentation',
      'Create a formal profile PDF for family',
    ),
    MenuItem(
      Icons.edit_note,
      'Confidential Notes & Observations',
      'Privately record thoughts on this match',
    ),
    MenuItem(
      Icons.shield,
      'Request Discreet Background Liaison',
      'Have our team discretely confirm details',
    ),
    MenuItem(
      Icons.star_outline,
      'Add to Matchmaker Curation',
      'Shortlist for matchmaker\'s evaluation',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = ((screenWidth / 400).clamp(0.6, 1.0)) * 0.8;

    final content = Container(
      padding: EdgeInsets.all(16 * scaleFactor),
      decoration: BoxDecoration(
        color: isDark ? Colors.brown[800] : Colors.amber[50],
        borderRadius: BorderRadius.circular(24 * scaleFactor),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12 * scaleFactor,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'What would you like to do?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28 * scaleFactor,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.amber[300] : Colors.brown[700],
            ),
          ),
          SizedBox(height: 24 * scaleFactor),
          ...menuItems.map(
            (item) => MenuItemWidget(item: item, scaleFactor: scaleFactor),
          ),
        ],
      ),
    );

    if (isDialog) {
      return SingleChildScrollView(child: content);
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16 * scaleFactor),
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 450),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;

  MenuItem(this.icon, this.title, this.subtitle);
}

class MenuItemWidget extends StatelessWidget {
  final MenuItem item;
  final double scaleFactor;

  const MenuItemWidget({
    Key? key,
    required this.item,
    required this.scaleFactor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    final Color buttonColor = isDark ? Colors.amber[700]! : Colors.amber[200]!;
    final Color iconColor = Colors.amber[900]!;
    final Color titleColor = Colors.brown[900]!;
    final Color subtitleColor = Colors.brown[700]!;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6 * scaleFactor),
      child: InkWell(
        onTap: () => debugPrint('Tapped: ${item.title}'),
        borderRadius: BorderRadius.circular(16 * scaleFactor),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: 12 * scaleFactor,
            horizontal: 12 * scaleFactor,
          ),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(16 * scaleFactor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(item.icon, size: 28 * scaleFactor, color: iconColor),
              SizedBox(width: 12 * scaleFactor),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16 * scaleFactor,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                      softWrap: true,
                    ),
                    SizedBox(height: 4 * scaleFactor),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: 12 * scaleFactor,
                        color: subtitleColor,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
