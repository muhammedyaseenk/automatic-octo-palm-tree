import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';
import '../shared/aurum_theme.dart';
import '../shared/aurum_home_content.dart';
import '../profile_dashboard/user_profile_home_page.dart' as profile;
import 'browse_profiles_page.dart';
import '../discover/discover_matches_page.dart';
import '../controllers/match_controller.dart';









class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  DateTime? _lastTapTime;
  int _notificationCount = 3; // TODO: Fetch from server

  /*
  NOTIFICATION SERVICE IMPLEMENTATION:
  
  Python Server (FastAPI/Flask):
  1. WebSocket endpoint for real-time notifications
  2. REST API: GET /api/notifications/count
  3. Firebase Cloud Messaging (FCM) for push notifications
  
  Required Python packages:
  - fastapi / flask
  - firebase-admin (for FCM)
  - websockets
  - redis (for notification queue)
  
  Flutter packages needed:
  - firebase_messaging: ^14.0.0
  - web_socket_channel: ^2.4.0
  - http: ^1.0.0
  
  Implementation:
  1. Connect to WebSocket on app start
  2. Listen for notification events
  3. Update _notificationCount in setState
  4. Show local notification using flutter_local_notifications
  5. Sync with server on app resume
  
  Python endpoint example:
  @app.get("/api/notifications/count")
  async def get_notification_count(user_id: str):
      count = await db.notifications.count_documents({
          "user_id": user_id,
          "read": False
      })
      return {"count": count}
  */

  @override
  void initState() {
    super.initState();
    _fetchNotificationCount();
    // TODO: Initialize WebSocket connection
    // TODO: Setup FCM listener
  }

  Future<void> _fetchNotificationCount() async {
    // TODO: Implement API call to fetch notification count
    /*
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/notifications/count'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _notificationCount = data['count'];
      });
    }
    */
  }

  void _handleNavTap(int index) {
    final now = DateTime.now();
    if (_lastTapTime != null && now.difference(_lastTapTime!).inSeconds < 2) {
      return;
    }
    _lastTapTime = now;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
        foregroundColor: Theme.of(context).brightness == Brightness.light
            ? Colors.black87
            : Colors.white70,
        title: Row(
          children: [
            const Iconify(
              EmojioneMonotone.tulip,
              color: gold700,
              size: 32,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Aurum',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: gold900,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  _showDummyDialog(context, 'Notifications', 'Show user notifications');
                },
                icon: const Icon(Icons.notifications_none_rounded, size: 24),
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _notificationCount > 9 ? '9+' : '$_notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey,
              backgroundImage: const NetworkImage(
                "https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg",
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.8),
                  radius: 1.2,
                  colors: [gold600.withOpacity(0.05), Colors.transparent],
                ),
              ),
            ),
          ),
          IndexedStack(
            index: _selectedIndex,
            children: [
              ChangeNotifierProvider(
                create: (context) => profile.AurumAppData(),
                child: const AurumHomeContent(),
              ),
              const DiscoverMatchesPage(),
              _MessagesTab(),
              _ProfileTab(),
            ],
          ),
        ],
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? gold300.withOpacity(0.5)
                      : Colors.grey.withOpacity(0.2),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 4),
            height: 52.0,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 900 : double.infinity),
                child: Row(
                  children: [
                    AurumNavItem(
                      icon: Icons.diamond,
                      label: 'Home',
                      selected: _selectedIndex == 0,
                      onTap: () => _handleNavTap(0),
                    ),
                    AurumNavItem(
                      icon: Icons.favorite_border,
                      label: 'Matches',
                      selected: _selectedIndex == 1,
                      onTap: () => _handleNavTap(1),
                    ),
                    AurumNavItem(
                      icon: Icons.chat_bubble_outline,
                      label: 'Messages',
                      selected: _selectedIndex == 2,
                      onTap: () => _handleNavTap(2),
                    ),
                    AurumNavItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      selected: _selectedIndex == 3,
                      onTap: () => _handleNavTap(3),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDummyDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('DUMMY FUNCTION\n\n$description'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _MatchesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Fixed header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Text(
                'Discover Matches',
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 56,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        // Scrollable cards
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    // Primary Actions Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Browse Profiles',
                            subtitle: 'Discover matches',
                            icon: Icons.search,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Daily Matches',
                            subtitle: '5 new today',
                            icon: Icons.favorite,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    // Interest Management
                    AurumCardItem(
                      title: 'Sent Interests',
                      subtitle: '8 pending responses',
                      icon: Icons.send,
                      onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
                    ),
                    AurumCardItem(
                      title: 'Received Interests',
                      subtitle: '4 new interests',
                      icon: Icons.inbox,
                      onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
                    ),
                    
                    // Collections Row
                    Row(
                      children: [
                        Expanded(
                          child: Consumer<MatchController>(
                            builder: (context, matchController, child) {
                              return AurumCardItem(
                                title: 'Liked Profiles',
                                subtitle: '${matchController.lovedProfiles.length} liked',
                                icon: Icons.favorite,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const BrowseProfilesPage(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Consumer<MatchController>(
                            builder: (context, matchController, child) {
                              return AurumCardItem(
                                title: 'Skipped Profiles',
                                subtitle: '${matchController.skippedProfiles.length} skipped',
                                icon: Icons.close,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const BrowseProfilesPage(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    // Advanced Features
                    AurumCardItem(
                      title: 'Advanced Search',
                      subtitle: 'Filter by preferences',
                      icon: Icons.tune,
                      onTap: () {
                        _showDummyDialog(context, 'Advanced Search', 'Advanced filtering options');
                      },
                    ),
                    AurumCardItem(
                      title: 'Compatibility Score',
                      subtitle: 'View match percentages',
                      icon: Icons.analytics,
                      onTap: () {
                        _showDummyDialog(context, 'Compatibility Score', 'Show compatibility analytics');
                      },
                    ),
                    
                    // Premium Features Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Who Viewed Me',
                            subtitle: '23 views',
                            icon: Icons.visibility,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Mutual Matches',
                            subtitle: '3 mutual',
                            icon: Icons.people,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const BrowseProfilesPage(),
                                ),
                              );
                            },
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
      ],
    );
  }

  void _showDummyDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('DUMMY FUNCTION\n\n$description'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _MessagesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Fixed header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Text(
                'Messages',
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 56,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        // Scrollable cards
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    // Active Communications
                    AurumCardItem(
                      title: 'Active Conversations',
                      subtitle: '5 ongoing chats',
                      icon: Icons.chat,
                      onTap: () {
                        _showDummyDialog(context, 'Active Conversations', 'Show ongoing conversations');
                      },
                    ),
                    
                    // Communication Options Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Video Calls',
                            subtitle: 'Start calls',
                            icon: Icons.video_call,
                            onTap: () {
                              _showDummyDialog(context, 'Video Calls', 'Video calling feature');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Voice Notes',
                            subtitle: '2 new',
                            icon: Icons.mic,
                            onTap: () {
                              _showDummyDialog(context, 'Voice Messages', 'Voice message feature');
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    // Message Management
                    AurumCardItem(
                      title: 'Message Requests',
                      subtitle: '3 pending requests',
                      icon: Icons.mail_outline,
                      onTap: () {
                        _showDummyDialog(context, 'Message Requests', 'Show message requests');
                      },
                    ),
                    AurumCardItem(
                      title: 'Archived Chats',
                      subtitle: '12 archived conversations',
                      icon: Icons.archive,
                      onTap: () {
                        _showDummyDialog(context, 'Archived Chats', 'Show archived conversations');
                      },
                    ),
                    
                    // Communication Settings Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Chat Settings',
                            subtitle: 'Privacy & preferences',
                            icon: Icons.settings,
                            onTap: () {
                              _showDummyDialog(context, 'Chat Settings', 'Communication preferences');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Block List',
                            subtitle: 'Manage blocked users',
                            icon: Icons.block,
                            onTap: () {
                              _showDummyDialog(context, 'Block List', 'Manage blocked contacts');
                            },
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
      ],
    );
  }

  void _showDummyDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('DUMMY FUNCTION\n\n$description'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Fixed header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Text(
                'My Profile',
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 56,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        // Scrollable cards
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    // Profile Management
                    AurumCardItem(
                      title: 'Edit Profile',
                      subtitle: '85% complete',
                      icon: Icons.edit,
                      onTap: () {
                        _showDummyDialog(context, 'Edit Profile', 'Edit your profile information');
                      },
                    ),
                    AurumCardItem(
                      title: 'Photo Gallery',
                      subtitle: '6 photos uploaded',
                      icon: Icons.photo_library,
                      onTap: () {
                        _showDummyDialog(context, 'Photo Gallery', 'Manage your photos');
                      },
                    ),
                    
                    // Privacy & Settings Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Privacy Settings',
                            subtitle: 'Control visibility',
                            icon: Icons.privacy_tip,
                            onTap: () {
                              _showDummyDialog(context, 'Privacy Settings', 'Manage privacy preferences');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Preferences',
                            subtitle: 'Match criteria',
                            icon: Icons.tune,
                            onTap: () {
                              _showDummyDialog(context, 'Preferences', 'Set matching preferences');
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    // Account Management
                    AurumCardItem(
                      title: 'Account Settings',
                      subtitle: 'Security & notifications',
                      icon: Icons.account_circle,
                      onTap: () {
                        _showDummyDialog(context, 'Account Settings', 'Manage account settings');
                      },
                    ),
                    AurumCardItem(
                      title: 'Subscription',
                      subtitle: 'Premium membership',
                      icon: Icons.star,
                      onTap: () {
                        _showDummyDialog(context, 'Subscription', 'Manage subscription');
                      },
                    ),
                    
                    // Support & Help Row
                    Row(
                      children: [
                        Expanded(
                          child: AurumCardItem(
                            title: 'Help & Support',
                            subtitle: 'Get assistance',
                            icon: Icons.help,
                            onTap: () {
                              _showDummyDialog(context, 'Help & Support', 'Contact support team');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AurumCardItem(
                            title: 'Feedback',
                            subtitle: 'Share your thoughts',
                            icon: Icons.feedback,
                            onTap: () {
                              _showDummyDialog(context, 'Feedback', 'Provide app feedback');
                            },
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
      ],
    );
  }

  void _showDummyDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('DUMMY FUNCTION\n\n$description'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}