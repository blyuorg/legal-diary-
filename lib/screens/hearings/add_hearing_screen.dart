import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/hearing_model.dart';
import '../../models/case_model.dart';
import '../../models/client_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/hearing_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/app_theme.dart';

class AddHearingScreen extends StatefulWidget {
  final CaseModel caseModel;
  final ClientModel client;

  const AddHearingScreen({super.key, required this.caseModel, required this.client});

  @override
  State<AddHearingScreen> createState() => _AddHearingScreenState();
}

class _AddHearingScreenState extends State<AddHearingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _purposeCtrl = TextEditingController();
  final _courtRoomCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _hearingDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _hearingTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void dispose() {
    _purposeCtrl.dispose();
    _courtRoomCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _hearingDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _hearingDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _hearingTime);
    if (picked != null) setState(() => _hearingTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<ap.AuthProvider>();
    final hearingProv = context.read<HearingProvider>();

    final scheduledDate = DateTime(
      _hearingDate.year,
      _hearingDate.month,
      _hearingDate.day,
      _hearingTime.hour,
      _hearingTime.minute,
    );

    final hearing = HearingModel(
      id: '',
      caseId: widget.caseModel.id,
      clientId: widget.client.id,
      lawyerId: auth.uid,
      clientName: widget.client.name,
      caseTitle: widget.caseModel.title,
      hearingDate: scheduledDate,
      purpose: _purposeCtrl.text.trim(),
      courtRoom: _courtRoomCtrl.text.trim(),
      isCompleted: false,
      notes: _notesCtrl.text.trim(),
    );

    final ok = await hearingProv.addHearing(hearing);
    if (mounted) {
      showSnackBar(
        context,
        ok ? 'Hearing scheduled & reminder set' : hearingProv.error ?? 'Error',
        isError: !ok,
      );
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hearingProv = context.watch<HearingProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Hearing')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.caseModel.title,
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primary)),
                    Text('${widget.client.name} • ${widget.caseModel.court}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _purposeCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Purpose of Hearing *',
                prefixIcon: Icon(Icons.gavel_outlined),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Purpose is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _courtRoomCtrl,
              decoration: const InputDecoration(
                labelText: 'Court Room',
                prefixIcon: Icon(Icons.meeting_room_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(formatDate(_hearingDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickTime,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        prefixIcon: Icon(Icons.access_time_outlined),
                      ),
                      child: Text(_hearingTime.format(context)),
                    ),
                  ),
                ),
              ],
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
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.statusBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.statusBlue.withOpacity(0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.notifications_outlined, size: 16, color: AppTheme.statusBlue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'A reminder notification will be sent 1 day before the hearing at 9:00 AM.',
                      style: TextStyle(fontSize: 12, color: AppTheme.statusBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: hearingProv.loading ? null : _save,
              child: hearingProv.loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Schedule Hearing'),
            ),
          ],
        ),
      ),
    );
  }
}
