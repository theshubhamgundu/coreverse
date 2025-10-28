import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/providers/theme_provider.dart';
import 'package:saveup_flutter/screens/auth/login_screen.dart';
import 'package:saveup_flutter/screens/security/security_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Consumer2<UserDataProvider, ThemeProvider>(
        builder: (context, userProvider, themeProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    userProvider.username.isNotEmpty
                        ? userProvider.username[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userProvider.username,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 32),
                _buildSettingsTile(
                  context,
                  'Dark Mode',
                  Icons.dark_mode,
                  trailing: Switch(
                    value: themeProvider.themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeProvider.setThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  ),
                ),
                const Divider(),
                _buildSettingsTile(
                  context,
                  'Notifications',
                  Icons.notifications,
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsTile(
                  context,
                  'Privacy & Security',
                  Icons.security,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SecurityScreen()),
                    );
                  },
                ),
                const Divider(),
                _buildSettingsTile(
                  context,
                  'Help & Support',
                  Icons.help,
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsTile(
                  context,
                  'About',
                  Icons.info,
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'SaveUp',
                      applicationVersion: '0.3.0',
                      applicationIcon: const Icon(Icons.savings, size: 48),
                      children: [
                        const Text(
                          'A comprehensive savings and investment management app',
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () async {
                    await userProvider.logout();
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    String title,
    IconData icon, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
