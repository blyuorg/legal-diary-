import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/client_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/client_provider.dart';
import '../../providers/case_provider.dart';
import '../../models/case_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

class AddEditClientScreen extends StatefulWidget {
  final ClientModel? client;

  const AddEditClientScreen({super.key, this.client});

  @override
  State<AddEditClientScreen> createState() => _AddEditClientScreenState();
}

class _AddEditClientScreenState extends State<AddEditClientScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _caseNumCtrl;
  late final TextEditingController _caseTitleCtrl;
  late final TextEditingController _courtCtrl;
  late final TextEditingController _caseNotesCtrl;
  String _caseType = AppConstants.caseTypes.first;
  DateTime _filedDate = DateTime.now();

  bool get _isEdit => widget.client != null;

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _caseType = c?.caseType ?? AppConstants.caseTypes.first;
    _caseNumCtrl = TextEditingController();
    _caseTitleCtrl = TextEditingController();
    _courtCtrl = TextEditingController();
    _caseNotesCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    _caseNumCtrl.dispose();
    _caseTitleCtrl.dispose();
    _courtCtrl.dispose();
    _caseNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _filedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _filedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<ap.AuthProvider>();
    final clientProv = context.read<ClientProvider>();
    final caseProv = context.read<CaseProvider>();

    if (_isEdit) {
      final updated = widget.client!.copyWith(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        caseType: _caseType,
        notes: _notesCtrl.text.trim(),
      );
      final ok = await clientProv.updateClient(updated);
      if (mounted) {
        showSnackBar(context, ok ? 'Client updated' : clientProv.error ?? 'Error', isError: !ok);
        if (ok) Navigator.pop(context);
      }
    } else {
      final client = ClientModel(
        id: '',
        lawyerId: auth.uid,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        caseType: _caseType,
        notes: _notesCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      final clientId = await clientProv.addClient(client);
      if (clientId == null) {
        if (mounted) showSnackBar(context, clientProv.error ?? 'Error', isError: true);
        return;
      }

      if (_caseTitleCtrl.text.trim().isNotEmpty) {
        final caseModel = CaseModel(
          id: '',
          clientId: clientId,
          lawyerId: auth.uid,
          caseNumber: _caseNumCtrl.text.trim(),
          title: _caseTitleCtrl.text.trim(),
          currentStage: AppConstants.caseStages.first,
          court: _courtCtrl.text.trim(),
          notes: _caseNotesCtrl.text.trim(),
          filedDate: _filedDate,
          updatedAt: DateTime.now(),
        );
        await caseProv.addCase(caseModel);
      }

      if (mounted) {
        showSnackBar(context, 'Client added successfully');
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientProv = context.watch<ClientProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Client' : 'Add Client')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionHeader(title: 'Client Details'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full Name *', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _caseType,
              decoration: const InputDecoration(labelText: 'Case Type', prefixIcon: Icon(Icons.category_outlined)),
              items: AppConstants.caseTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _caseType = v ?? _caseType),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes_outlined),
                alignLabelWithHint: true,
              ),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: 24),
              _SectionHeader(title: 'Case Details (Optional)'),
              const SizedBox(height: 4),
              const Text(
                'You can add a case now or later from the client detail screen.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caseNumCtrl,
                decoration: const InputDecoration(labelText: 'Case Number', prefixIcon: Icon(Icons.tag)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caseTitleCtrl,
                decoration: const InputDecoration(labelText: 'Case Title', prefixIcon: Icon(Icons.title)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _courtCtrl,
                decoration: const InputDecoration(labelText: 'Court', prefixIcon: Icon(Icons.account_balance_outlined)),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Filed Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(formatDate(_filedDate)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caseNotesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Case Notes',
                  prefixIcon: Icon(Icons.notes_outlined),
                  alignLabelWithHint: true,
                ),
              ),
            ],
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: clientProv.loading ? null : _save,
              child: clientProv.loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Update Client' : 'Save Client'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppTheme.primary,
      ),
    );
  }
}
