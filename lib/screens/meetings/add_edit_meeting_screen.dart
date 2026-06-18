import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/client_meeting_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/client_meeting_provider.dart';
import '../../utils/app_theme.dart';

class AddEditMeetingScreen extends StatefulWidget {
  final ClientMeeting? meeting;

  const AddEditMeetingScreen({super.key, this.meeting});

  @override
  State<AddEditMeetingScreen> createState() => _AddEditMeetingScreenState();
}

class _AddEditMeetingScreenState extends State<AddEditMeetingScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;

  late DateTime _scheduledAt;
  late int _reminderMinutes;
  bool _syncCalendar = true;

  bool get _isEditing => widget.meeting != null;

  @override
  void initState() {
    super.initState();
    final m = widget.meeting;
    _titleCtrl = TextEditingController(text: m?.title ?? '');
    _descCtrl = TextEditingController(text: m?.description ?? '');
    _nameCtrl = TextEditingController(text: m?.clientName ?? '');
    _phoneCtrl = TextEditingController(text: m?.clientPhone ?? '');
    _emailCtrl = TextEditingController(text: m?.clientEmail ?? '');
    _scheduledAt =
        m?.scheduledAt ?? DateTime.now().add(const Duration(hours: 1));
    _reminderMinutes = m?.reminderMinutes ?? 30;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ── Date / Time picker ─────────────────────────────────────────────────────

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _scheduledAt = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<ClientMeetingProvider>();
    final uid = context.read<ap.AuthProvider>().uid;

    bool ok;
    if (_isEditing) {
      final updated = widget.meeting!.copyWith(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        clientName: _nameCtrl.text.trim(),
        clientPhone: _phoneCtrl.text.trim(),
        clientEmail: _emailCtrl.text.trim(),
        scheduledAt: _scheduledAt,
        reminderMinutes: _reminderMinutes,
      );
      ok = await prov.update(updated);
    } else {
      final draft = ClientMeeting.blank(uid).copyWith(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        clientName: _nameCtrl.text.trim(),
        clientPhone: _phoneCtrl.text.trim(),
        clientEmail: _emailCtrl.text.trim(),
        scheduledAt: _scheduledAt,
        reminderMinutes: _reminderMinutes,
      );
      ok = await prov.add(draft, syncCalendar: _syncCalendar);
    }

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(prov.error ?? 'Something went wrong'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<ClientMeetingProvider>().loading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Meeting' : 'New Meeting'),
        actions: [
          if (loading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Meeting Details ───────────────────────────────────────────
            _SectionHeader(
                icon: Icons.video_call_rounded, label: 'Meeting Details'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration:
                  _inputDeco('Meeting Title', Icons.title_rounded),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: _inputDeco(
                  'Agenda / Notes (optional)', Icons.notes_rounded),
            ),

            const SizedBox(height: 24),

            // ── Client Information ────────────────────────────────────────
            _SectionHeader(
                icon: Icons.person_outline, label: 'Client Information'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDeco('Client Name', Icons.person_rounded),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: _inputDeco(
                  'Phone Number (with country code, e.g. +91...)',
                  Icons.phone_rounded),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDeco('Email Address', Icons.email_rounded),
            ),

            const SizedBox(height: 24),

            // ── Schedule ──────────────────────────────────────────────────
            _SectionHeader(
                icon: Icons.schedule_rounded, label: 'Schedule'),
            const SizedBox(height: 12),

            // Date & Time picker button
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppTheme.divider),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: AppTheme.primary, size: 20),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, d MMMM yyyy')
                              .format(_scheduledAt),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('h:mm a').format(_scheduledAt),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        color: AppTheme.textSecondary),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Reminder selector
            const Text(
              'Reminder before meeting',
              style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [15, 30, 60].map((min) {
                final label = min == 60 ? '1 hour' : '$min min';
                final selected = _reminderMinutes == min;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _reminderMinutes = min),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding:
                          const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.primary
                            : Colors.white,
                        border: Border.all(
                          color: selected
                              ? AppTheme.primary
                              : AppTheme.divider,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // ── Google Calendar Sync (new meetings only) ──────────────────
            if (!_isEditing) ...[
              _SectionHeader(
                  icon: Icons.calendar_month_rounded,
                  label: 'Google Calendar'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                      color: _syncCalendar
                          ? const Color(0xFF4285F4).withOpacity(0.4)
                          : AppTheme.divider),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _syncCalendar
                            ? const Color(0xFF4285F4).withOpacity(0.1)
                            : AppTheme.divider.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.event_rounded,
                          size: 20,
                          color: _syncCalendar
                              ? const Color(0xFF4285F4)
                              : AppTheme.textSecondary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Create Google Calendar Event',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary)),
                          Text(
                            _syncCalendar
                                ? 'Adds to calendar + generates Meet link + emails client'
                                : 'App only — no calendar event or email',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _syncCalendar,
                      onChanged: (v) =>
                          setState(() => _syncCalendar = v),
                      activeColor: const Color(0xFF4285F4),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Submit button
            ElevatedButton.icon(
              onPressed: loading ? null : _submit,
              icon: Icon(_isEditing
                  ? Icons.save_rounded
                  : Icons.video_call_rounded),
              label: Text(
                  _isEditing ? 'Save Changes' : 'Schedule Meeting'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      );
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppTheme.primary),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
