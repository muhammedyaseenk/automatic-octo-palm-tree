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

class MenuItemWidget extends StatefulWidget {
  final MenuItem item;
  final double scaleFactor;

  const MenuItemWidget({
    Key? key,
    required this.item,
    required this.scaleFactor,
  }) : super(key: key);

  @override
  State<MenuItemWidget> createState() => _MenuItemWidgetState();
}

class _MenuItemWidgetState extends State<MenuItemWidget> {
  bool _isPressed = false;
  DateTime? _lastTap;

  // void _handleTap() {
  //   final now = DateTime.now();
  //   if (_lastTap != null && now.difference(_lastTap!).inSeconds < 2) {
  //     return; // Prevent rapid clicks
  //   }
  //   _lastTap = now;

  //   setState(() {
  //     _isPressed = true;
  //   });

  //   debugPrint('Tapped: ${widget.item.title}');

  //   // Reset visual feedback after 1 second
  //   Future.delayed(const Duration(seconds: 1), () {
  //     if (mounted) {
  //       setState(() {
  //         _isPressed = false;
  //       });
  //     }
  //   });
  // }

  void _handleTap() {
  final now = DateTime.now();
  if (_lastTap != null && now.difference(_lastTap!).inSeconds < 1) {
    return;
  }
  _lastTap = now;

  setState(() => _isPressed = true);

  Future.delayed(const Duration(milliseconds: 150), () {
    if (mounted) {
      setState(() => _isPressed = false);
      _showLuxuryRestrictedDialog();   // <-- NEW FUNCTION
    }
  });
}

void _showLuxuryRestrictedDialog() {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(28),
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.amber.shade200.withOpacity(.4),
              width: 1.2,
            ),
            color: Colors.black.withOpacity(0.65),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.45),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome,
                  color: Colors.amber.shade300, size: 42),

              const SizedBox(height: 18),

              Text(
                "Exclusive Feature",
                style: TextStyle(
                  fontFamily: "Cormorant Garamond",
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.amber.shade200,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              Text(
                "This premium service is not available under your current plan.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: Colors.amber.shade100.withOpacity(0.85),
                  fontFamily: "Cormorant Garamond",
                ),
              ),

              const SizedBox(height: 26),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.amber.shade300.withOpacity(.9),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 28),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Understood",
                  style: TextStyle(
                    fontFamily: "Cormorant Garamond",
                    fontSize: 18,
                    color: Colors.brown.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        ),
        child: ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0).animate(
            CurvedAnimation(
              parent: anim,
              curve: Curves.easeOutExpo,
            ),
          ),
          child: child,
        ),
      );
    },
  );
}



  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    final Color buttonColor = _isPressed 
        ? (isDark ? Colors.amber[800]! : Colors.amber[300]!)
        : (isDark ? Colors.amber[700]! : Colors.amber[200]!);
    final Color iconColor = Colors.amber[900]!;
    final Color titleColor = Colors.brown[900]!;
    final Color subtitleColor = Colors.brown[700]!;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6 * widget.scaleFactor),
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(16 * widget.scaleFactor),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            vertical: 12 * widget.scaleFactor,
            horizontal: 12 * widget.scaleFactor,
          ),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(16 * widget.scaleFactor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(widget.item.icon, size: 28 * widget.scaleFactor, color: iconColor),
              SizedBox(width: 12 * widget.scaleFactor),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: TextStyle(
                        fontSize: 16 * widget.scaleFactor,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                      softWrap: true,
                    ),
                    SizedBox(height: 4 * widget.scaleFactor),
                    Text(
                      widget.item.subtitle,
                      style: TextStyle(
                        fontSize: 12 * widget.scaleFactor,
                        color: subtitleColor,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
              if (_isPressed)
                Icon(Icons.check_circle, 
                     size: 20 * widget.scaleFactor, 
                     color: Colors.green[700]),
            ],
          ),
        ),
      ),
    );
  }
}
