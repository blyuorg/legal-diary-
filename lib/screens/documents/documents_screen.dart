import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../models/client_model.dart';
import '../../models/document_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/case_provider.dart';
import '../../providers/document_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/document_card.dart';

class DocumentsScreen extends StatelessWidget {
  final ClientModel client;

  const DocumentsScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final caseProv = context.watch<CaseProvider>();
    final docProv = context.watch<DocumentProvider>();
    final auth = context.read<ap.AuthProvider>();
    final caseModel = caseProv.getCaseForClient(client.id);

    if (caseModel == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: AppTheme.divider),
            SizedBox(height: 12),
            Text(
              'No case found. Add a case first.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          if (docProv.uploading)
            LinearProgressIndicator(
              value: docProv.uploadProgress > 0 ? docProv.uploadProgress : null,
              backgroundColor: AppTheme.divider,
              color: AppTheme.primary,
              minHeight: 4,
            ),
          Expanded(
            child: StreamBuilder<List<DocumentModel>>(
              stream: docProv.documentsStream(caseModel.id),
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data ?? [];

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          size: 64,
                          color: AppTheme.divider,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No documents yet',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: docProv.uploading
                              ? null
                              : () => _pickAndUpload(
                                    context,
                                    caseId: caseModel.id,
                                    clientId: client.id,
                                    lawyerId: auth.uid,
                                  ),
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload PDF'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final doc = docs[i];
                    return DocumentCard(
                      document: doc,
                      onView: () => _viewPdf(context, doc),
                      onDelete: () async {
                        final confirm = await showConfirmDialog(
                          context,
                          title: 'Delete Document',
                          content: 'Remove "${doc.fileName}" permanently?',
                        );
                        if (confirm && context.mounted) {
                          await context.read<DocumentProvider>().deleteDocument(
                                caseId: caseModel.id,
                                docId: doc.id,
                                storagePath: doc.storagePath,
                              );
                        }
                      },
                      onStatusChange: (status) =>
                          context.read<DocumentProvider>().updateStatus(
                                caseModel.id,
                                doc.id,
                                status,
                              ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: docProv.uploading
            ? null
            : () => _pickAndUpload(
                  context,
                  caseId: caseModel.id,
                  clientId: client.id,
                  lawyerId: auth.uid,
                ),
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload PDF'),
      ),
    );
  }

  Future<void> _pickAndUpload(
    BuildContext context, {
    required String caseId,
    required String clientId,
    required String lawyerId,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    final picked = result.files.first;
    if (picked.path == null) return;

    final file = File(picked.path!);
    final fileSize = await file.length();

    if (!context.mounted) return;

    final docProv = context.read<DocumentProvider>();
    final ok = await docProv.uploadDocument(
      file: file,
      fileName: picked.name,
      caseId: caseId,
      clientId: clientId,
      lawyerId: lawyerId,
      fileSize: fileSize,
      notes: '',
    );

    if (context.mounted) {
      showSnackBar(
        context,
        ok ? '${picked.name} uploaded successfully' : docProv.error ?? 'Upload failed',
        isError: !ok,
      );
    }
  }

  void _viewPdf(BuildContext context, DocumentModel doc) {
    if (doc.fileUrl.isEmpty) {
      showSnackBar(
        context,
        'Document URL unavailable. Try re-uploading the file.',
        isError: true,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PdfViewerScreen(document: doc),
      ),
    );
  }
}

class _PdfViewerScreen extends StatelessWidget {
  final DocumentModel document;

  const _PdfViewerScreen({required this.document});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(document.fileName, overflow: TextOverflow.ellipsis),
      ),
      body: SfPdfViewer.network(
        document.fileUrl,
        enableDoubleTapZooming: true,
      ),
    );
  }
}
