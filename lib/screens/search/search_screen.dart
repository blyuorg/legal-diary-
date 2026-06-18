import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';
import '../../providers/case_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/client_card.dart';
import '../../utils/helpers.dart';
import '../clients/client_detail_screen.dart';
import '../clients/add_edit_client_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _stageFilter = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clientProv = context.watch<ClientProvider>();
    final caseProv = context.watch<CaseProvider>();

    final filteredClients = clientProv.clients.where((c) {
      return _query.isEmpty || c.name.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    final filteredCases = caseProv.allCases.where((c) {
      return _stageFilter.isEmpty || c.currentStage == _stageFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search clients by name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  'Filter by stage:',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StageChip(
                          label: 'All',
                          selected: _stageFilter.isEmpty,
                          onSelected: (_) => setState(() => _stageFilter = ''),
                        ),
                        ...AppConstants.caseStages.map(
                          (s) => _StageChip(
                            label: s,
                            selected: _stageFilter == s,
                            onSelected: (_) =>
                                setState(() => _stageFilter = _stageFilter == s ? '' : s),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          if (_query.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  const Text(
                    'Clients',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(width: 6),
                  Text('${filteredClients.length}', style: const TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: filteredClients.isEmpty
                  ? const Center(
                      child: Text('No clients match your search', style: TextStyle(color: AppTheme.textSecondary)),
                    )
                  : ListView.builder(
                      itemCount: filteredClients.length,
                      itemBuilder: (ctx, i) {
                        final client = filteredClients[i];
                        return ClientCard(
                          client: client,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClientDetailScreen(client: client),
                            ),
                          ),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditClientScreen(client: client),
                            ),
                          ),
                          onDelete: () async {
                            final confirm = await showConfirmDialog(
                              context,
                              title: 'Delete Client',
                              content: 'Delete ${client.name} and all related data?',
                            );
                            if (confirm && context.mounted) {
                              await context.read<ClientProvider>().deleteClient(client.id, client.lawyerId);
                            }
                          },
                        );
                      },
                    ),
            ),
          ] else if (_stageFilter.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  const Text(
                    'Cases',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(width: 6),
                  Text('${filteredCases.length}', style: const TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: filteredCases.isEmpty
                  ? const Center(
                      child: Text('No cases in this stage', style: TextStyle(color: AppTheme.textSecondary)),
                    )
                  : ListView.builder(
                      itemCount: filteredCases.length,
                      itemBuilder: (ctx, i) {
                        final c = filteredCases[i];
                        final client = clientProv.getById(c.clientId);
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppTheme.primary,
                              child: Icon(Icons.folder, color: Colors.white, size: 18),
                            ),
                            title: Text(c.title,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            subtitle: Text(
                              '${client?.name ?? ''} • ${c.court}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                c.currentStage,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            onTap: () {
                              if (client != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ClientDetailScreen(client: client),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
            ),
          ] else
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search, size: 64, color: AppTheme.divider),
                    SizedBox(height: 12),
                    Text(
                      'Search clients or filter cases by stage',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _StageChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        selected: selected,
        onSelected: onSelected,
        selectedColor: AppTheme.primary.withOpacity(0.15),
        checkmarkColor: AppTheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      ),
    );
  }
}
