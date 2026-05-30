import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:openess/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    if (!authProvider.isAuthenticated) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(l10n.signInToViewProfile),
          ],
        ),
      );
    }

    final user = authProvider.user!;
    final userProfile = authProvider.userProfile;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile header
          CircleAvatar(
            radius: 50,
            backgroundColor: theme.primaryColor,
            child: Text(
              userProfile?.fullName.substring(0, 1).toUpperCase() ?? 
              user.email!.substring(0, 1).toUpperCase(),
              style: const TextStyle(fontSize: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userProfile?.fullName ?? user.email ?? '',
            style: theme.textTheme.headlineSmall,
          ),
          if (userProfile?.email != null)
            Text(
              userProfile!.email,
              style: theme.textTheme.bodyMedium,
            ),
          const SizedBox(height: 32),

          // Settings
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(themeProvider.isDarkMode
                      ? Icons.light_mode
                      : Icons.dark_mode),
                  title: Text(l10n.darkMode),
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  subtitle: Text(
                    themeProvider.locale.languageCode == 'km'
                        ? l10n.khmer
                        : l10n.english,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => themeProvider.toggleLocale(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sign out
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => authProvider.signOut(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text(l10n.signOut),
            ),
          ),
        ],
      ),
    );
  }
}

