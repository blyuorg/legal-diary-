import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/client_meeting_model.dart';
import '../../providers/client_meeting_provider.dart';
import '../../utils/app_theme.dart';
import 'add_edit_meeting_screen.dart';

class MeetingDetailScreen extends StatelessWidget {
  final ClientMeeting meeting;

  const MeetingDetailScreen({super.key, required this.meeting});

  // ── Helpers ────────────────────────────────────────────────────────────────

  Color get _statusColor {
    switch (meeting.status) {
      case MeetingStatus.today:
        return AppTheme.accent;
      case MeetingStatus.upcoming:
        return AppTheme.statusBlue;
      case MeetingStatus.completed:
        return AppTheme.statusGreen;
    }
  }

  /// Builds the canonical share message used by all sharing channels.
  String _buildShareMessage() {
    final date = DateFormat('d MMMM yyyy').format(meeting.scheduledAt);
    final time = DateFormat('h:mm a').format(meeting.scheduledAt);
    return 'Hello ${meeting.clientName},\n\n'
        'Your meeting is scheduled.\n\n'
        'Meeting Link:\n${meeting.meetLink}\n\n'
        'Date: $date\n'
        'Time: $time';
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _joinMeeting(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      _snack(context, 'Meeting link not available');
      return;
    }

    final Uri uri;
    try {
      uri = Uri.parse(meeting.meetLink);
      if (!uri.hasScheme || uri.host.isEmpty) throw const FormatException();
    } catch (_) {
      if (context.mounted) _snack(context, 'Invalid meeting link');
      return;
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      _snack(context, 'Could not open meeting link');
    }
  }

  Future<void> _copyLink(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      _snack(context, 'Meeting link not available');
      return;
    }
    await Clipboard.setData(ClipboardData(text: meeting.meetLink));
    if (context.mounted) _snack(context, 'Meeting link copied!');
  }

  Future<void> _shareLink(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      _snack(context, 'Meeting link not available');
      return;
    }
    await Share.share(
      _buildShareMessage(),
      subject: 'Meeting Invitation – ${meeting.title}',
    );
  }

  Future<void> _shareWhatsApp(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      _snack(context, 'Meeting link not available');
      return;
    }

    final phone = meeting.clientPhone.replaceAll(RegExp(r'[^\d+]'), '');
    final msg = Uri.encodeComponent(_buildShareMessage());

    final waUri = phone.isNotEmpty
        ? Uri.parse('https://wa.me/$phone?text=$msg')
        : Uri.parse('https://wa.me/?text=$msg');

    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      _snack(context, 'WhatsApp not installed');
    }
  }

  Future<void> _shareSMS(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      _snack(context, 'Meeting link not available');
      return;
    }

    final phone = meeting.clientPhone.replaceAll(RegExp(r'[^\d+]'), '');
    final body = Uri.encodeComponent(_buildShareMessage());

    // iOS uses & to separate the number from the body; Android uses ?
    final separator = Platform.isIOS ? '&' : '?';
    final smsUrl = phone.isNotEmpty
        ? 'sms:$phone${separator}body=$body'
        : 'sms:?body=$body';

    final smsUri = Uri.parse(smsUrl);

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else if (context.mounted) {
      _snack(context, 'Unable to open SMS app');
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _edit(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditMeetingScreen(meeting: meeting),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Meeting'),
        content:
            const Text('This meeting will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final ok = await context
        .read<ClientMeetingProvider>()
        .delete(meeting);
    if (ok && context.mounted) Navigator.pop(context);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('EEEE, d MMMM yyyy').format(meeting.scheduledAt);
    final timeStr = DateFormat('h:mm a').format(meeting.scheduledAt);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Hero header ────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _statusColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon:
                    const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: () => _edit(context),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.white),
                onPressed: () => _delete(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _statusColor,
                      _statusColor.withOpacity(0.7),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusBadge(status: meeting.status),
                        const SizedBox(height: 8),
                        Text(
                          meeting.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person_outline,
                                color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              meeting.clientName,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // ── Date & time card ────────────────────────────────────
                _InfoCard(children: [
                  _InfoRow(
                    icon: Icons.calendar_month_rounded,
                    label: 'Date',
                    value: dateStr,
                    iconColor: _statusColor,
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    icon: Icons.access_time_rounded,
                    label: 'Time',
                    value: timeStr,
                    iconColor: _statusColor,
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    icon: Icons.notifications_outlined,
                    label: 'Reminder',
                    value: meeting.reminderMinutes == 60
                        ? '1 hour before'
                        : '${meeting.reminderMinutes} minutes before',
                    iconColor: AppTheme.textSecondary,
                  ),
                ]),

                // ── Client info card ────────────────────────────────────
                _InfoCard(children: [
                  const _CardTitle(icon: Icons.person_rounded, label: 'Client'),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.person_outline,
                    label: 'Name',
                    value: meeting.clientName,
                  ),
                  if (meeting.clientPhone.isNotEmpty) ...[
                    const Divider(height: 16),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: meeting.clientPhone,
                    ),
                  ],
                  if (meeting.clientEmail.isNotEmpty) ...[
                    const Divider(height: 16),
                    _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: meeting.clientEmail,
                    ),
                  ],
                ]),

                // ── Agenda card ─────────────────────────────────────────
                if (meeting.description.isNotEmpty)
                  _InfoCard(children: [
                    const _CardTitle(
                        icon: Icons.notes_rounded, label: 'Agenda / Notes'),
                    const SizedBox(height: 10),
                    Text(
                      meeting.description,
                      style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                          height: 1.5),
                    ),
                  ]),

                // ── Meeting link card ───────────────────────────────────
                _InfoCard(children: [
                  const _CardTitle(
                      icon: Icons.link_rounded, label: 'Meeting Link'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.videocam_rounded,
                            size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            meeting.meetLink.isNotEmpty
                                ? meeting.meetLink
                                : 'No link available',
                            style: TextStyle(
                              fontSize: 12,
                              color: meeting.meetLink.isNotEmpty
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (meeting.meetLink.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.copy_rounded,
                                size: 16, color: AppTheme.textSecondary),
                            onPressed: () => _copyLink(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: 'Copy link',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Join Meeting button
                  ElevatedButton.icon(
                    onPressed: () => _joinMeeting(context),
                    icon: const Icon(Icons.video_call_rounded),
                    label: const Text('Join Meeting'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _statusColor,
                      minimumSize: const Size.fromHeight(50),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ]),

                // ── Invite / share card ─────────────────────────────────
                _InfoCard(children: [
                  const _CardTitle(
                      icon: Icons.share_rounded, label: 'Invite Client'),
                  const SizedBox(height: 12),

                  // WhatsApp invite
                  _BigActionBtn(
                    icon: Icons.chat_rounded,
                    label: 'Invite via WhatsApp',
                    subtitle: meeting.clientPhone.isNotEmpty
                        ? 'Send to ${meeting.clientPhone}'
                        : 'Open WhatsApp',
                    bgColor: const Color(0xFF25D366),
                    onTap: () => _shareWhatsApp(context),
                  ),

                  const SizedBox(height: 10),

                  // SMS invite
                  _BigActionBtn(
                    icon: Icons.sms_rounded,
                    label: 'Invite via SMS',
                    subtitle: meeting.clientPhone.isNotEmpty
                        ? 'Send to ${meeting.clientPhone}'
                        : 'Open SMS app',
                    bgColor: const Color(0xFF1565C0),
                    onTap: () => _shareSMS(context),
                  ),

                  const SizedBox(height: 10),

                  // Native share sheet
                  _BigActionBtn(
                    icon: Icons.share_outlined,
                    label: 'Share Meeting Link',
                    subtitle: 'Share via any app',
                    bgColor: AppTheme.primary,
                    onTap: () => _shareLink(context),
                  ),
                ]),

                // ── Complete / incomplete toggle ─────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await context
                          .read<ClientMeetingProvider>()
                          .markCompleted(
                            meeting.id,
                            completed: !meeting.isCompleted,
                          );
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: Icon(meeting.isCompleted
                        ? Icons.replay_rounded
                        : Icons.check_circle_outline),
                    label: Text(meeting.isCompleted
                        ? 'Mark as Upcoming'
                        : 'Mark as Completed'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: meeting.isCompleted
                          ? AppTheme.textSecondary
                          : AppTheme.statusGreen,
                      side: BorderSide(
                        color: meeting.isCompleted
                            ? AppTheme.divider
                            : AppTheme.statusGreen,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final MeetingStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CardTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon,
            size: 18, color: iconColor ?? AppTheme.textSecondary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
          ],
        ),
      ],
    );
  }
}

class _BigActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color bgColor;
  final VoidCallback onTap;

  const _BigActionBtn({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bgColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: bgColor,
                    )),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary)),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: bgColor, size: 20),
          ],
        ),
      ),
    );
  }
}
