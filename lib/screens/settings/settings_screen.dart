import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/theme_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import 'terms_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<ap.AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── DISPLAY ──────────────────────────────────────────────────────
          _SectionHeader(label: 'DISPLAY'),
          SwitchListTile(
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode_outlined,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
            title: const Text('Dark Mode'),
            subtitle: Text(isDark ? 'Dark theme active' : 'Light theme active'),
            value: isDark,
            onChanged: (val) => theme.setDark(val),
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── LEGAL ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'LEGAL'),
          _NavTile(
            icon: Icons.description_outlined,
            iconColor: AppTheme.statusBlue,
            title: 'Terms & Conditions',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TermsScreen(type: LegalDocType.terms),
              ),
            ),
          ),
          _NavTile(
            icon: Icons.lock_outline,
            iconColor: AppTheme.statusGreen,
            title: 'Privacy Policy',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TermsScreen(type: LegalDocType.privacy),
              ),
            ),
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── ABOUT ─────────────────────────────────────────────────────────
          _SectionHeader(label: 'ABOUT'),
          _InfoTile(
            icon: Icons.info_outline,
            iconColor: AppTheme.accent,
            title: 'App Version',
            trailing: '1.0.0 (Build 1)',
          ),
          _InfoTile(
            icon: Icons.account_circle_outlined,
            iconColor: AppTheme.statusOrange,
            title: 'Account',
            trailing: auth.user?.email ?? '',
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── ACCOUNT ───────────────────────────────────────────────────────
          _SectionHeader(label: 'ACCOUNT'),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sign Out'),
              onPressed: () async {
                final confirm = await showConfirmDialog(
                  context,
                  title: 'Sign Out',
                  content: 'Are you sure you want to sign out?',
                  confirmLabel: 'Sign Out',
                  confirmColor: AppTheme.primary,
                );
                if (confirm && context.mounted) {
                  await context.read<ap.AuthProvider>().signOut();
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.cleaning_services_outlined),
              label: const Text('Clear All My Data'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.statusOrange,
                side: const BorderSide(color: AppTheme.statusOrange),
              ),
              onPressed: () => _confirmClearData(context, auth),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Delete Account'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
              ),
              onPressed: () => _confirmDeleteAccount(context, auth),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _confirmClearData(
      BuildContext context, ap.AuthProvider auth) async {
    final uid = auth.user?.uid;
    if (uid == null) return;

    final confirm = await showConfirmDialog(
      context,
      title: 'Clear All Data',
      content:
          'This will permanently delete all your clients, cases, hearings, '
          'and documents. Your account and profile will remain. '
          'This action cannot be undone.',
      confirmLabel: 'Clear',
      confirmColor: AppTheme.statusOrange,
    );
    if (!confirm || !context.mounted) return;

    try {
      await FirestoreService().clearAllUserData(uid);
      if (context.mounted) {
        showSnackBar(context, 'All data cleared successfully.');
      }
    } catch (e) {
      if (context.mounted) {
        showSnackBar(context, 'Error clearing data: $e', isError: true);
      }
    }
  }

  Future<void> _confirmDeleteAccount(
      BuildContext context, ap.AuthProvider auth) async {
    final confirm = await showConfirmDialog(
      context,
      title: 'Delete Account',
      content:
          'This will permanently delete your account and profile. '
          'Your cases, clients, and hearing data will remain in the database '
          'but will no longer be accessible. This action cannot be undone.',
      confirmLabel: 'Delete',
      confirmColor: AppTheme.error,
    );
    if (!confirm || !context.mounted) return;

    final ok = await auth.deleteAccount();
    if (!context.mounted) return;
    if (!ok) {
      showSnackBar(
        context,
        auth.error ?? 'Failed to delete account.',
        isError: true,
      );
    }
    // On success, AuthProvider emits unauthenticated, app navigates to LoginScreen automatically.
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: isDark ? Colors.white54 : AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String trailing;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Text(title),
      trailing: Text(
        trailing,
        style: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.white54 : AppTheme.textSecondary,
        ),
      ),
    );
  }
}
