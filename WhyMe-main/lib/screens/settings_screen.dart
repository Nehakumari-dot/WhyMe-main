import 'package:flutter/material.dart';
import '../utils/app_preferences.dart';
import '../utils/vibration_utils.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = AppPreferences.soundEnabled;
  bool _vibrationEnabled = AppPreferences.vibrationEnabled;
  bool _notificationsEnabled = AppPreferences.notificationsEnabled;

  void _toggleSound(bool value) {
    setState(() {
      _soundEnabled = value;
      AppPreferences.soundEnabled = value;
    });
    VibrationUtils.light();
  }

  void _toggleVibration(bool value) {
    setState(() {
      _vibrationEnabled = value;
      AppPreferences.vibrationEnabled = value;
    });
    if (value) VibrationUtils.light();
  }

  void _toggleNotifications(bool value) {
    setState(() {
      _notificationsEnabled = value;
      AppPreferences.notificationsEnabled = value;
    });
    VibrationUtils.light();
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'WhyMe - Truth or Dare respects your privacy. This app:\n\n'
          '• Does not collect personal data\n'
          '• Stores settings locally on your device\n'
          '• Does not require internet connection\n'
          '• Does not share data with third parties\n\n'
          'All game data remains on your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            VibrationUtils.light();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFd533f9), // Purple
              Color(0xFFff3b5c), // Pink/Red
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),
              
              // Settings Section
              const Text(
                'Preferences',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              
              _buildSettingTile(
                icon: Icons.volume_up,
                title: 'Sound Effects',
                value: _soundEnabled,
                onChanged: _toggleSound,
              ),
              const SizedBox(height: 12),
              
              _buildSettingTile(
                icon: Icons.vibration,
                title: 'Vibration',
                value: _vibrationEnabled,
                onChanged: _toggleVibration,
              ),
              const SizedBox(height: 12),
              
              _buildSettingTile(
                icon: Icons.notifications,
                title: 'Notifications',
                value: _notificationsEnabled,
                onChanged: _toggleNotifications,
              ),
              
              const SizedBox(height: 40),
              
              // Statistics Section
              const Text(
                'Statistics',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              
              _buildInfoTile(
                icon: Icons.games,
                title: 'Total Rounds Played',
                value: '${AppPreferences.totalRounds}',
              ),
              const SizedBox(height: 12),
              
              _buildInfoTile(
                icon: Icons.favorite,
                title: 'Most Used Mode',
                value: _getMostUsedMode(),
              ),
              
              const SizedBox(height: 40),
              
              // About Section
              const Text(
                'About',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              
              _buildInfoTile(
                icon: Icons.info,
                title: 'Version',
                value: '1.0.0',
              ),
              const SizedBox(height: 12),
              
              _buildActionTile(
                icon: Icons.privacy_tip,
                title: 'Privacy Policy',
                onTap: _showPrivacyPolicy,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Colors.purpleAccent,
        inactiveThumbColor: Colors.white60,
        inactiveTrackColor: Colors.black26,
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        trailing: Text(
          value,
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white70,
          size: 16,
        ),
        onTap: () {
          VibrationUtils.light();
          onTap();
        },
      ),
    );
  }

  String _getMostUsedMode() {
    final modes = ['Friends', '18-', 'Adult', 'Couples', 'Family'];
    String mostUsed = 'None';
    int maxUsage = 0;

    for (String mode in modes) {
      int usage = AppPreferences.getModeUsage(mode);
      if (usage > maxUsage) {
        maxUsage = usage;
        mostUsed = mode;
      }
    }

    return mostUsed;
  }
}