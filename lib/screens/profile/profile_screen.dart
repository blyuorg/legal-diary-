import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/profile_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/profile_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<ap.AuthProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final profile = profileProv.profile ??
        ProfileModel(
          uid: auth.uid,
          name: auth.displayName,
          email: auth.user?.email ?? '',
          phone: '',
          organization: '',
          location: '',
          licenseNumber: '',
          specialization: '',
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Profile updates via stream — pull-to-refresh is a no-op
        },
        child: ListView(
          children: [
            _ProfileHeader(profile: profile, profileProv: profileProv, uid: auth.uid),
            const SizedBox(height: 8),
            _InfoSection(profile: profile),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profile'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(profile: profile),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final ProfileModel profile;
  final ProfileProvider profileProv;
  final String uid;

  const _ProfileHeader({
    required this.profile,
    required this.profileProv,
    required this.uid,
  });

  Future<void> _pickAndUpload(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    if (!context.mounted) return;
    final ok = await profileProv.uploadPhoto(uid, result.files.single.path!);
    if (context.mounted) {
      showSnackBar(
        context,
        ok ? 'Photo updated' : (profileProv.error ?? 'Upload failed'),
        isError: !ok,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.primary, AppTheme.primary.withOpacity(0.85)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: cs.primary.withOpacity(0.3),
                backgroundImage:
                    profile.photoUrl != null ? NetworkImage(profile.photoUrl!) : null,
                child: profile.photoUrl == null
                    ? Text(
                        _initials(profile.name),
                        style: const TextStyle(
                          fontSize: 30,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: profileProv.loading ? null : () => _pickAndUpload(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: profileProv.loading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            profile.name.isEmpty ? 'Your Name' : profile.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.email,
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
          if (profile.specialization.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                profile.specialization,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts.last[0]}'.toUpperCase();
  }
}

class _InfoSection extends StatelessWidget {
  final ProfileModel profile;
  const _InfoSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final labelColor = isDark ? Colors.white54 : AppTheme.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        color: cardColor,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'PERSONAL INFORMATION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: labelColor,
                  ),
                ),
              ),
              const Divider(),
              _InfoTile(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: profile.phone,
                color: AppTheme.primary,
              ),
              _InfoTile(
                icon: Icons.business_outlined,
                label: 'Firm / Organization',
                value: profile.organization,
                color: AppTheme.accent,
              ),
              _InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: profile.location,
                color: AppTheme.statusBlue,
              ),
              _InfoTile(
                icon: Icons.badge_outlined,
                label: 'License Number',
                value: profile.licenseNumber,
                color: AppTheme.statusGreen,
              ),
              _InfoTile(
                icon: Icons.work_outline,
                label: 'Specialization',
                value: profile.specialization,
                color: AppTheme.statusOrange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final empty = value.isEmpty;
    return ListTile(
      dense: true,
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: isDark ? Colors.white54 : AppTheme.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        empty ? 'Not set' : value,
        style: TextStyle(
          fontSize: 14,
          color: empty
              ? (isDark ? Colors.white38 : AppTheme.divider)
              : (isDark ? Colors.white : AppTheme.textPrimary),
          fontStyle: empty ? FontStyle.italic : FontStyle.normal,
        ),
      ),
    );
  }
}

// ─── Edit Profile Screen ───────────────────────────────────────────────────

class EditProfileScreen extends StatefulWidget {
  final ProfileModel profile;
  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _orgCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _specCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl = TextEditingController(text: p.name);
    _phoneCtrl = TextEditingController(text: p.phone);
    _orgCtrl = TextEditingController(text: p.organization);
    _locationCtrl = TextEditingController(text: p.location);
    _licenseCtrl = TextEditingController(text: p.licenseNumber);
    _specCtrl = TextEditingController(text: p.specialization);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _locationCtrl.dispose();
    _licenseCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profileProv = context.read<ProfileProvider>();
    final updated = widget.profile.copyWith(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      organization: _orgCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      licenseNumber: _licenseCtrl.text.trim(),
      specialization: _specCtrl.text.trim(),
    );
    final ok = await profileProv.update(updated);
    if (mounted) {
      showSnackBar(
        context,
        ok ? 'Profile updated' : (profileProv.error ?? 'Update failed'),
        isError: !ok,
      );
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProv = context.watch<ProfileProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _orgCtrl,
              decoration: const InputDecoration(
                labelText: 'Firm / Organization',
                prefixIcon: Icon(Icons.business_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _licenseCtrl,
              decoration: const InputDecoration(
                labelText: 'Bar Council / License Number',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _specCtrl,
              decoration: const InputDecoration(
                labelText: 'Specialization',
                hintText: 'e.g. Criminal, Family, Corporate...',
                prefixIcon: Icon(Icons.work_outline),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: profileProv.loading ? null : _save,
              child: profileProv.loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Save Changes'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
