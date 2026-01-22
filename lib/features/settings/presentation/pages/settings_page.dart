import 'package:flutter/material.dart';

/// Settings page with account, notifications, theme, language, and accessibility
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _screenReaderEnabled = false;
  bool _highContrastMode = false;
  String _themeMode = 'System';
  String _language = 'English';
  String _fontSize = 'Medium';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Account section
          _buildSectionHeader('Account'),
          _buildListTile(
            icon: Icons.person,
            title: 'Profile',
            subtitle: 'Edit your profile information',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.email,
            title: 'Email',
            subtitle: 'user@example.com',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.lock,
            title: 'Change Password',
            onTap: () {},
          ),
          const Divider(),

          // Notifications section
          _buildSectionHeader('Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive alerts and reminders'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text('Sound'),
            subtitle: const Text('Play notification sounds'),
            value: _soundEnabled,
            onChanged: (value) {
              setState(() {
                _soundEnabled = value;
              });
            },
          ),
          _buildListTile(
            icon: Icons.schedule,
            title: 'Quiet Hours',
            subtitle: 'Not set',
            onTap: () => _showQuietHoursDialog(),
          ),
          const Divider(),

          // Appearance section
          _buildSectionHeader('Appearance'),
          _buildListTile(
            icon: Icons.palette,
            title: 'Theme',
            subtitle: _themeMode,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeDialog(),
          ),
          _buildListTile(
            icon: Icons.language,
            title: 'Language',
            subtitle: _language,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageDialog(),
          ),
          const Divider(),

          // Accessibility section
          _buildSectionHeader('Accessibility'),
          SwitchListTile(
            secondary: const Icon(Icons.accessibility),
            title: const Text('Screen Reader'),
            subtitle: const Text('Enable voice guidance'),
            value: _screenReaderEnabled,
            onChanged: (value) {
              setState(() {
                _screenReaderEnabled = value;
              });
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.contrast),
            title: const Text('High Contrast'),
            subtitle: const Text('Increase color contrast'),
            value: _highContrastMode,
            onChanged: (value) {
              setState(() {
                _highContrastMode = value;
              });
            },
          ),
          _buildListTile(
            icon: Icons.format_size,
            title: 'Font Size',
            subtitle: _fontSize,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFontSizeDialog(),
          ),
          _buildListTile(
            icon: Icons.closed_caption,
            title: 'Closed Captions',
            subtitle: 'Caption preferences',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.keyboard,
            title: 'Keyboard Navigation',
            subtitle: 'Configure shortcuts',
            onTap: () {},
          ),
          const Divider(),

          // Data & Storage section
          _buildSectionHeader('Data & Storage'),
          _buildListTile(
            icon: Icons.cloud_download,
            title: 'Offline Content',
            subtitle: 'Manage downloaded lessons',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.cleaning_services,
            title: 'Clear Cache',
            subtitle: '234 MB',
            onTap: () => _showClearCacheDialog(),
          ),
          _buildListTile(
            icon: Icons.download,
            title: 'Export Data',
            subtitle: 'Download your learning data',
            onTap: () {},
          ),
          const Divider(),

          // Privacy & Security section
          _buildSectionHeader('Privacy & Security'),
          _buildListTile(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.description,
            title: 'Terms of Service',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.shield,
            title: 'Data Usage',
            subtitle: 'How we use your data',
            onTap: () {},
          ),
          const Divider(),

          // About section
          _buildSectionHeader('About'),
          _buildListTile(
            icon: Icons.info,
            title: 'App Version',
            subtitle: '1.0.0 (Build 100)',
          ),
          _buildListTile(
            icon: Icons.help,
            title: 'Help & Support',
            onTap: () {},
          ),
          _buildListTile(
            icon: Icons.rate_review,
            title: 'Rate the App',
            onTap: () {},
          ),
          const Divider(),

          // Danger zone
          _buildSectionHeader('Account Management'),
          _buildListTile(
            icon: Icons.logout,
            title: 'Sign Out',
            iconColor: Colors.orange,
            onTap: () => _showSignOutDialog(),
          ),
          _buildListTile(
            icon: Icons.delete_forever,
            title: 'Delete Account',
            iconColor: Colors.red,
            onTap: () => _showDeleteAccountDialog(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing,
      onTap: onTap,
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Light'),
              value: 'Light',
              groupValue: _themeMode,
              onChanged: (value) {
                setState(() {
                  _themeMode = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Dark'),
              value: 'Dark',
              groupValue: _themeMode,
              onChanged: (value) {
                setState(() {
                  _themeMode = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('System'),
              value: 'System',
              groupValue: _themeMode,
              onChanged: (value) {
                setState(() {
                  _themeMode = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'English',
              groupValue: _language,
              onChanged: (value) {
                setState(() {
                  _language = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Spanish'),
              value: 'Spanish',
              groupValue: _language,
              onChanged: (value) {
                setState(() {
                  _language = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('French'),
              value: 'French',
              groupValue: _language,
              onChanged: (value) {
                setState(() {
                  _language = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Font Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Small'),
              value: 'Small',
              groupValue: _fontSize,
              onChanged: (value) {
                setState(() {
                  _fontSize = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Medium'),
              value: 'Medium',
              groupValue: _fontSize,
              onChanged: (value) {
                setState(() {
                  _fontSize = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Large'),
              value: 'Large',
              groupValue: _fontSize,
              onChanged: (value) {
                setState(() {
                  _fontSize = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Extra Large'),
              value: 'Extra Large',
              groupValue: _fontSize,
              onChanged: (value) {
                setState(() {
                  _fontSize = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showQuietHoursDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quiet Hours'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Set a time range when you don\'t want to receive notifications.'),
            SizedBox(height: 16),
            // Time pickers would go here
            Text('Feature coming soon!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will delete temporary files and may free up storage space. Your progress and downloaded content will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to login
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This action cannot be undone. All your data, progress, and achievements will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              // Show confirmation and delete account
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
