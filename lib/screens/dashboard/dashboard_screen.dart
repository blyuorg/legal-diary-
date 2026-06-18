import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/dashboard_provider.dart';
import '../../providers/hearing_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/hearing_card.dart';
import '../clients/clients_screen.dart';
import '../hearings/hearings_screen.dart';
import '../meetings/meetings_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _DashboardTab(),
    ClientsScreen(),
    HearingsScreen(),
    MeetingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Clients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event),
            label: 'Hearings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_call_outlined),
            activeIcon: Icon(Icons.video_call),
            label: 'Meetings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<ap.AuthProvider>().uid;
      final dash = context.read<DashboardProvider>();
      dash.loadStats(uid);
      dash.listenToUpcomingHearings(uid);
    });
  }

  Future<void> _refresh() async {
    final uid = context.read<ap.AuthProvider>().uid;
    await context.read<DashboardProvider>().refresh(uid);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<ap.AuthProvider>();
    final dash = context.watch<DashboardProvider>();
    final hearingProv = context.read<HearingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('LegalDiary'),
            Text(
              'Welcome, ${auth.displayName}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppTheme.primary,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (dash.loading)
              const Center(child: CircularProgressIndicator())
            else
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.75,
                children: [
                  StatCard(
                    label: 'Clients',
                    value: dash.totalClients,
                    icon: Icons.people,
                    color: AppTheme.primary,
                  ),
                  StatCard(
                    label: 'Active Cases',
                    value: dash.activeCases,
                    icon: Icons.folder_open,
                    color: AppTheme.accent,
                  ),
                  StatCard(
                    label: 'Upcoming',
                    value: dash.upcomingHearings,
                    icon: Icons.event,
                    color: AppTheme.statusBlue,
                  ),
                ],
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Hearings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (dash.nextHearings.isNotEmpty)
                  Text(
                    '${dash.nextHearings.length} next',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (dash.nextHearings.isEmpty)
              const _EmptyState(
                icon: Icons.event_available,
                message: 'No upcoming hearings',
              )
            else
              ...dash.nextHearings.map(
                (h) => HearingCard(
                  hearing: h,
                  onToggleComplete: () =>
                      hearingProv.markComplete(h.id, !h.isCompleted),
                  showClient: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppTheme.divider),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
