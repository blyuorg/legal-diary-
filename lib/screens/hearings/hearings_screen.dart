import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/hearing_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/hearing_card.dart';

class HearingsScreen extends StatefulWidget {
  const HearingsScreen({super.key});

  @override
  State<HearingsScreen> createState() => _HearingsScreenState();
}

class _HearingsScreenState extends State<HearingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hearingProv = context.watch<HearingProvider>();
    final now = DateTime.now();

    final upcoming = hearingProv.hearings
        .where((h) => !h.isCompleted && !h.hearingDate.isBefore(
              DateTime(now.year, now.month, now.day),
            ))
        .toList();

    final completed = hearingProv.hearings
        .where((h) => h.isCompleted || h.hearingDate.isBefore(
              DateTime(now.year, now.month, now.day),
            ))
        .toList()
      ..sort((a, b) => b.hearingDate.compareTo(a.hearingDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hearings'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppTheme.accent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Upcoming (${upcoming.length})'),
            Tab(text: 'Past (${completed.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _HearingList(hearings: upcoming, hearingProv: hearingProv, emptyMessage: 'No upcoming hearings'),
          _HearingList(hearings: completed, hearingProv: hearingProv, emptyMessage: 'No past hearings'),
        ],
      ),
    );
  }
}

class _HearingList extends StatelessWidget {
  final List hearings;
  final HearingProvider hearingProv;
  final String emptyMessage;

  const _HearingList({
    required this.hearings,
    required this.hearingProv,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (hearings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_outlined, size: 64, color: AppTheme.divider),
            const SizedBox(height: 12),
            Text(emptyMessage, style: const TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: hearings.length,
      itemBuilder: (ctx, i) {
        final h = hearings[i];
        return HearingCard(
          hearing: h,
          onToggleComplete: () => hearingProv.markComplete(h.id, !h.isCompleted),
          onDelete: () async {
            final confirm = await showConfirmDialog(
              ctx,
              title: 'Delete Hearing',
              content: 'Remove this hearing permanently?',
            );
            if (confirm) await hearingProv.deleteHearing(h.id);
          },
        );
      },
    );
  }
}
