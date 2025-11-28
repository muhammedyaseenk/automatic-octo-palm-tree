import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ProfileStatus { incomplete, pendingVerification, verified, rejected }
enum UserType { free, premium }

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  ProfileStatus profileStatus = ProfileStatus.incomplete;
  UserType userType = UserType.free;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile Setup', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (profileStatus) {
      case ProfileStatus.incomplete:
        return _buildProfileForm();
      case ProfileStatus.pendingVerification:
        return _buildPendingVerification();
      case ProfileStatus.verified:
        return _buildVerifiedProfile();
      case ProfileStatus.rejected:
        return _buildRejectedProfile();
    }
  }

  Widget _buildProfileForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Complete Your Profile',
            style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Fill all details to get verified and access other profiles',
            style: GoogleFonts.plusJakartaSans(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          
          _buildFormField('Full Name', Icons.person),
          _buildFormField('Age', Icons.cake),
          _buildFormField('Occupation', Icons.work),
          _buildFormField('Education', Icons.school),
          _buildFormField('Location', Icons.location_on),
          _buildFormField('Religion', Icons.temple_hindu),
          _buildFormField('Caste', Icons.family_restroom),
          
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  profileStatus = ProfileStatus.pendingVerification;
                });
              },
              child: const Text('Submit for Verification'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildPendingVerification() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hourglass_empty, size: 80, color: Colors.orange),
            const SizedBox(height: 24),
            Text(
              'Verification Pending',
              style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              'Your profile is under admin review. You\'ll be notified once verified.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  profileStatus = ProfileStatus.verified;
                });
              },
              child: const Text('Simulate Approval (Demo)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifiedProfile() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Profile Verified! You can now browse matches.',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          _buildAccessCard(
            'Browse Profiles',
            'View basic info of other verified users',
            Icons.search,
            true,
            () => _showAccessDialog('Browse Profiles', 'You can view basic profile information'),
          ),
          
          _buildAccessCard(
            'Send Interest',
            'Express interest in profiles you like',
            Icons.favorite,
            true,
            () => _showAccessDialog('Send Interest', 'You can send interest to other users'),
          ),
          
          _buildAccessCard(
            'View Full Details',
            'See complete profile details of users who accepted your interest',
            Icons.visibility,
            userType == UserType.premium,
            () => userType == UserType.premium 
                ? _showAccessDialog('Full Details', 'You can view complete profile details')
                : _showUpgradeDialog(),
          ),
          
          _buildAccessCard(
            'Contact Information',
            'Get contact details after mutual interest',
            Icons.contact_phone,
            userType == UserType.premium,
            () => userType == UserType.premium 
                ? _showAccessDialog('Contact Info', 'You can access contact information')
                : _showUpgradeDialog(),
          ),
          
          const SizedBox(height: 24),
          if (userType == UserType.free)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    userType = UserType.premium;
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                child: const Text('Upgrade to Premium'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRejectedProfile() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cancel, size: 80, color: Colors.red),
            const SizedBox(height: 24),
            Text(
              'Profile Rejected',
              style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              'Your profile was rejected. Please update your information and resubmit.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  profileStatus = ProfileStatus.incomplete;
                });
              },
              child: const Text('Update Profile'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessCard(String title, String subtitle, IconData icon, bool hasAccess, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: hasAccess ? Colors.green : Colors.grey),
        title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: Icon(
          hasAccess ? Icons.check_circle : Icons.lock,
          color: hasAccess ? Colors.green : Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showAccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Premium Feature'),
        content: const Text('This feature requires a premium subscription. Upgrade to access full profile details and contact information.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                userType = UserType.premium;
              });
            },
            child: const Text('Upgrade Now'),
          ),
        ],
      ),
    );
  }
}