import 'package:flutter/material.dart';

import './landing_pages/home_page.dart';
import './landing_pages/contact_page.dart';
import './landing_pages/philosophy.dart';
import './auth/login_page.dart';
import './auth/signup_page.dart';
import './dashboard/dashboard_page.dart';
import './onboarding/profile_creation_page.dart';
import './onboarding/review_page.dart';
import './onboarding/admin_approval_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => HomePage(),
          settings: settings,
        );

      case '/login':
        return MaterialPageRoute(
          builder: (_) => const AurumLoginPage(),
          settings: settings,
        );

      case '/signup':
        return MaterialPageRoute(
          builder: (_) => const CreateAccountPage(),
          settings: settings,
        );

      case '/contact':
        return MaterialPageRoute(
          builder: (_) => const ContactPage(),
          settings: settings,
        );

      case '/philosophy':
        return MaterialPageRoute(
          builder: (_) => const PhilosophyPage(),
          settings: settings,
        );

      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const DashboardPage(),
          settings: settings,
        );

      case '/profile-creation':
        return MaterialPageRoute(
          builder: (_) => const ProfileCreationPage(),
          settings: settings,
        );

      case '/review':
        return MaterialPageRoute(
          builder: (_) => const ReviewPage(),
          settings: settings,
        );

      case '/admin-approval':
        return MaterialPageRoute(
          builder: (_) => const AdminApprovalPage(),
          settings: settings,
        );

      default:
        // fallback: go home
        return MaterialPageRoute(
          builder: (_) => HomePage(),
          settings: settings,
        );
    }
  }
}
