import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/client_model.dart';
import '../../models/case_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/case_provider.dart';
import '../../providers/hearing_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/case_progress_widget.dart';
import '../../widgets/hearing_card.dart';
import '../hearings/add_hearing_screen.dart';
import '../documents/documents_screen.dart';
import 'add_edit_client_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  final ClientModel client;

  const ClientDetailScreen({super.key, required this.client});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditClientScreen(client: widget.client),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Case'),
            Tab(text: 'Hearings'),
            Tab(text: 'Documents'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CaseTab(client: widget.client),
          _HearingsTab(client: widget.client),
          DocumentsScreen(client: widget.client),
        ],
      ),
    );
  }
}

// ──────────── CASE TAB ────────────

class _CaseTab extends StatelessWidget {
  final ClientModel client;
  const _CaseTab({required this.client});

  @override
  Widget build(BuildContext context) {
    final caseProv = context.watch<CaseProvider>();
    final auth = context.read<ap.AuthProvider>();

    return StreamBuilder<CaseModel?>(
      stream: caseProv.caseStreamForClient(client.id, auth.uid),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final caseModel = snapshot.data;

        if (caseModel == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.folder_open, size: 64, color: AppTheme.divider),
                const SizedBox(height: 12),
                const Text(
                  'No case yet',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditClientScreen(client: client),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Case'),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            caseModel.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            client.caseType,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF7A5C00),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Case No.', value: caseModel.caseNumber),
                    _InfoRow(label: 'Court', value: caseModel.court),
                    _InfoRow(label: 'Filed', value: formatDate(caseModel.filedDate)),
                    if (caseModel.notes.isNotEmpty)
                      _InfoRow(label: 'Notes', value: caseModel.notes),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CaseProgressWidget(
                  caseModel: caseModel,
                  onStageSelected: (stage) async {
                    final confirm = await showConfirmDialog(
                      context,
                      title: 'Update Stage',
                      content: 'Set case stage to "$stage"?',
                      confirmLabel: 'Update',
                      confirmColor: AppTheme.primary,
                    );
                    if (confirm && context.mounted) {
                      await context.read<CaseProvider>().updateStage(caseModel.id, stage);
                    }
                  },
                ),
              ),
            ),
            if (client.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Client Notes',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(client.notes, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ──────────── HEARINGS TAB ────────────

class _HearingsTab extends StatelessWidget {
  final ClientModel client;
  const _HearingsTab({required this.client});

  @override
  Widget build(BuildContext context) {
    final hearingProv = context.read<HearingProvider>();
    final caseProv = context.watch<CaseProvider>();
    final auth = context.read<ap.AuthProvider>();
    final caseModel = caseProv.getCaseForClient(client.id);

    return StreamBuilder(
      stream: caseModel != null
          ? hearingProv.hearingsStreamForCase(caseModel.id, auth.uid)
          : const Stream.empty(),
      builder: (ctx, snapshot) {
        final hearings = snapshot.data ?? [];

        return Scaffold(
          body: hearings.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_outlined, size: 64, color: AppTheme.divider),
                      SizedBox(height: 12),
                      Text(
                        'No hearings yet',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: hearings.length,
                  itemBuilder: (_, i) {
                    final h = hearings[i];
                    return HearingCard(
                      hearing: h,
                      showClient: false,
                      onToggleComplete: () =>
                          hearingProv.markComplete(h.id, !h.isCompleted),
                      onDelete: () async {
                        final confirm = await showConfirmDialog(
                          ctx,
                          title: 'Delete Hearing',
                          content: 'Remove this hearing?',
                        );
                        if (confirm) await hearingProv.deleteHearing(h.id);
                      },
                    );
                  },
                ),
          floatingActionButton: caseModel != null
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddHearingScreen(
                        caseModel: caseModel,
                        client: client,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Hearing'),
                )
              : null,
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(
            ' : ',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
