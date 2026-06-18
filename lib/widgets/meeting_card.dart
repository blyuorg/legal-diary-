import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_meeting_model.dart';
import '../utils/app_theme.dart';

class MeetingCard extends StatelessWidget {
  final ClientMeeting meeting;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;

  const MeetingCard({
    super.key,
    required this.meeting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleComplete,
  });

  // ── Status colours ─────────────────────────────────────────────────────────

  static Color _borderColor(MeetingStatus s) {
    switch (s) {
      case MeetingStatus.today:
        return AppTheme.accent;
      case MeetingStatus.upcoming:
        return AppTheme.statusBlue;
      case MeetingStatus.completed:
        return AppTheme.statusGreen;
    }
  }

  static Color _chipBg(MeetingStatus s) =>
      _borderColor(s).withOpacity(0.12);

  static Color _chipFg(MeetingStatus s) => _borderColor(s);

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _joinMeeting(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meeting link not available')),
      );
      return;
    }

    final Uri uri;
    try {
      uri = Uri.parse(meeting.meetLink);
      if (!uri.hasScheme || uri.host.isEmpty) throw const FormatException();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid meeting link')),
        );
      }
      return;
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open meeting link')),
      );
    }
  }

  Future<void> _shareWhatsApp(BuildContext context) async {
    if (meeting.meetLink.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meeting link not available')),
      );
      return;
    }

    final date = DateFormat('d MMMM yyyy').format(meeting.scheduledAt);
    final time = DateFormat('h:mm a').format(meeting.scheduledAt);
    final phone = meeting.clientPhone.replaceAll(RegExp(r'[^\d+]'), '');

    final msg = Uri.encodeComponent(
      'Hello ${meeting.clientName},\n\n'
      'Your meeting is scheduled.\n\n'
      'Meeting Link:\n${meeting.meetLink}\n\n'
      'Date: $date\n'
      'Time: $time',
    );

    final waUri = phone.isNotEmpty
        ? Uri.parse('https://wa.me/$phone?text=$msg')
        : Uri.parse('https://wa.me/?text=$msg');

    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp not installed')),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final status = meeting.status;
    final borderClr = _borderColor(status);
    final dateStr =
        DateFormat('d MMM, h:mm a').format(meeting.scheduledAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Coloured left accent bar
                Container(width: 5, color: borderClr),

                // Card content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status chip + date row
                        Row(
                          children: [
                            _StatusChip(status: status),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 13,
                                    color: AppTheme.textSecondary),
                                const SizedBox(width: 3),
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Title
                        Text(
                          meeting.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 4),

                        // Client name
                        Row(
                          children: [
                            const Icon(Icons.person_outline,
                                size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                meeting.clientName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (meeting.meetLink.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.videocam_rounded,
                                  size: 14, color: borderClr),
                              const SizedBox(width: 3),
                              Text(
                                'Meet ready',
                                style: TextStyle(
                                    fontSize: 11, color: borderClr),
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 6),

                        // Action row
                        Row(
                          children: [
                            // Join button
                            _ActionBtn(
                              icon: Icons.video_call_rounded,
                              label: 'Join',
                              color: AppTheme.statusBlue,
                              onTap: () => _joinMeeting(context),
                            ),

                            const SizedBox(width: 6),

                            // WhatsApp button
                            _ActionBtn(
                              icon: Icons.chat_rounded,
                              label: 'WhatsApp',
                              color: const Color(0xFF25D366),
                              onTap: () => _shareWhatsApp(context),
                            ),

                            const Spacer(),

                            // Options menu
                            _OptionsMenu(
                              meeting: meeting,
                              onEdit: onEdit,
                              onDelete: onDelete,
                              onToggleComplete: onToggleComplete,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final MeetingStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final bg = MeetingCard._chipBg(status);
    final fg = MeetingCard._chipFg(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color)),
          ],
        ),
      ),
    );
  }
}

class _OptionsMenu extends StatelessWidget {
  final ClientMeeting meeting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;

  const _OptionsMenu({
    required this.meeting,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert,
          size: 20, color: AppTheme.textSecondary),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'copy',
          child: _menuItem(Icons.copy_rounded, 'Copy Link'),
        ),
        PopupMenuItem(
          value: 'edit',
          child: _menuItem(Icons.edit_outlined, 'Edit'),
        ),
        PopupMenuItem(
          value: 'complete',
          child: _menuItem(
            meeting.isCompleted
                ? Icons.replay_rounded
                : Icons.check_circle_outline,
            meeting.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: _menuItem(Icons.delete_outline, 'Delete',
              color: AppTheme.error),
        ),
      ],
      onSelected: (v) async {
        switch (v) {
          case 'copy':
            await Clipboard.setData(
                ClipboardData(text: meeting.meetLink));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Meeting link copied to clipboard')),
              );
            }
            break;
          case 'edit':
            onEdit();
            break;
          case 'complete':
            onToggleComplete();
            break;
          case 'delete':
            onDelete();
            break;
        }
      },
    );
  }

  Widget _menuItem(IconData icon, String label, {Color? color}) => Row(
        children: [
          Icon(icon,
              size: 18,
              color: color ?? AppTheme.textSecondary),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: color ?? AppTheme.textPrimary, fontSize: 14)),
        ],
      );
}
