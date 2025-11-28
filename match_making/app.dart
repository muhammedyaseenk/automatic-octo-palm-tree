import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/match_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/message_controller.dart';
import 'controllers/user_controller.dart';
import 'discover/discover_matches_page.dart';

class MatchMakingApp extends StatelessWidget {
  const MatchMakingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => MatchController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => MessageController()),
        ChangeNotifierProvider(create: (_) => UserController()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Aurum — Discover Matches",
        theme: ThemeData(
          primarySwatch: Colors.amber,
          fontFamily: 'PlusJakartaSans',
        ),
        home: const DiscoverMatchesPage(),
      ),
    );
  }
}