import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/client_meeting_model.dart';
import '../../providers/client_meeting_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/meeting_card.dart';
import 'add_edit_meeting_screen.dart';
import 'meeting_detail_screen.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    // Auto-select Today tab if meetings exist for today
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<ClientMeetingProvider>();
      if (prov.today.isNotEmpty) _tabs.animateTo(1);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openAdd() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const AddEditMeetingScreen()),
    );
  }

  void _openDetail(ClientMeeting m) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => MeetingDetailScreen(meeting: m)),
    );
  }

  void _openEdit(ClientMeeting m) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddEditMeetingScreen(meeting: m)),
    );
  }

  Future<void> _confirmDelete(ClientMeeting m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Meeting'),
        content: Text('Delete "${m.title}"?'),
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
    if (ok == true && mounted) {
      await context.read<ClientMeetingProvider>().delete(m);
    }
  }

  Future<void> _toggleComplete(ClientMeeting m) async {
    await context.read<ClientMeetingProvider>().markCompleted(
          m.id,
          completed: !m.isCompleted,
        );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ClientMeetingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Meetings'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: AppTheme.accent,
          indicatorWeight: 3,
          tabs: [
            _TabLabel(
                label: 'Upcoming',
                count: prov.upcoming.length,
                color: AppTheme.statusBlue),
            _TabLabel(
                label: 'Today',
                count: prov.today.length,
                color: AppTheme.accent),
            _TabLabel(
                label: 'Completed',
                count: prov.completed.length,
                color: AppTheme.statusGreen),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Stats banner ─────────────────────────────────────────────
          _StatsBanner(
            upcoming: prov.upcoming.length,
            today: prov.today.length,
            completed: prov.completed.length,
          ),

          // ── Tab views ────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _MeetingList(
                  meetings: prov.upcoming,
                  emptyIcon: Icons.upcoming_rounded,
                  emptyMsg: 'No upcoming meetings',
                  emptySubMsg: 'Tap + to schedule a new meeting',
                  onTap: _openDetail,
                  onEdit: _openEdit,
                  onDelete: _confirmDelete,
                  onToggleComplete: _toggleComplete,
                ),
                _MeetingList(
                  meetings: prov.today,
                  emptyIcon: Icons.today_rounded,
                  emptyMsg: "No meetings today",
                  emptySubMsg: 'Your schedule is clear for today',
                  onTap: _openDetail,
                  onEdit: _openEdit,
                  onDelete: _confirmDelete,
                  onToggleComplete: _toggleComplete,
                ),
                _MeetingList(
                  meetings: prov.completed,
                  emptyIcon: Icons.check_circle_outline,
                  emptyMsg: 'No completed meetings',
                  emptySubMsg: 'Completed meetings will appear here',
                  onTap: _openDetail,
                  onEdit: _openEdit,
                  onDelete: _confirmDelete,
                  onToggleComplete: _toggleComplete,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Meeting'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ── Stats banner ───────────────────────────────────────────────────────────────

class _StatsBanner extends StatelessWidget {
  final int upcoming;
  final int today;
  final int completed;

  const _StatsBanner({
    required this.upcoming,
    required this.today,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _StatChip(
              value: upcoming,
              label: 'Upcoming',
              icon: Icons.schedule_rounded,
              color: AppTheme.statusBlue),
          const SizedBox(width: 8),
          _StatChip(
              value: today,
              label: 'Today',
              icon: Icons.today_rounded,
              color: AppTheme.accent),
          const SizedBox(width: 8),
          _StatChip(
              value: completed,
              label: 'Done',
              icon: Icons.check_circle_rounded,
              color: AppTheme.statusGreen),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white60),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab label with count badge ─────────────────────────────────────────────────

class _TabLabel extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _TabLabel({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Meeting list ───────────────────────────────────────────────────────────────

class _MeetingList extends StatelessWidget {
  final List<ClientMeeting> meetings;
  final IconData emptyIcon;
  final String emptyMsg;
  final String emptySubMsg;
  final void Function(ClientMeeting) onTap;
  final void Function(ClientMeeting) onEdit;
  final void Function(ClientMeeting) onDelete;
  final void Function(ClientMeeting) onToggleComplete;

  const _MeetingList({
    required this.meetings,
    required this.emptyIcon,
    required this.emptyMsg,
    required this.emptySubMsg,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (meetings.isEmpty) {
      return _EmptyState(
          icon: emptyIcon, message: emptyMsg, sub: emptySubMsg);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: meetings.length,
      itemBuilder: (_, i) {
        final m = meetings[i];
        return MeetingCard(
          meeting: m,
          onTap: () => onTap(m),
          onEdit: () => onEdit(m),
          onDelete: () => onDelete(m),
          onToggleComplete: () => onToggleComplete(m),
        );
      },
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String sub;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppTheme.primary.withOpacity(0.4)),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
