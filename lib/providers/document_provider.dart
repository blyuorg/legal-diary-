import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/document_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class DocumentProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  final StorageService _storage = StorageService();

  double _uploadProgress = 0;
  bool _uploading = false;
  String? _error;

  double get uploadProgress => _uploadProgress;
  bool get uploading => _uploading;
  String? get error => _error;

  /// Stream from subcollection cases/{caseId}/documents.
  Stream<List<DocumentModel>> documentsStream(String caseId) {
    return _firestore.documentsStream(caseId);
  }

  Future<bool> uploadDocument({
    required File file,
    required String fileName,
    required String caseId,
    required String clientId,
    required String lawyerId,
    required int fileSize,
    required String notes,
  }) async {
    _uploading = true;
    _uploadProgress = 0;
    _error = null;
    notifyListeners();

    try {
      final task = _storage.uploadPdf(
        caseId: caseId,
        file: file,
        fileName: fileName,
      );

      final subscription = task.snapshotEvents.listen(
        (snapshot) {
          if (snapshot.totalBytes > 0) {
            _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
            notifyListeners();
          }
        },
        onError: (e) => print('[DocumentProvider] Progress stream error: $e'),
      );

      final TaskSnapshot snapshot = await task;
      await subscription.cancel();

      if (snapshot.state != TaskState.success) {
        throw Exception('Upload did not complete (state: ${snapshot.state})');
      }

      // Get URL directly from the snapshot ref — avoids object-not-found race.
      final String url;
      try {
        url = await snapshot.ref.getDownloadURL();
      } on FirebaseException catch (e) {
        if (e.code == 'object-not-found') {
          throw Exception('Upload succeeded but file is not accessible. '
              'Ensure Firebase Storage is enabled in the Firebase Console.');
        }
        rethrow;
      }

      if (url.isEmpty) throw Exception('Received an empty download URL.');

      final storagePath = _storage.getDocumentStoragePath(
        caseId: caseId,
        fileName: fileName,
      );

      final doc = DocumentModel(
        id: '',
        caseId: caseId,
        clientId: clientId,
        lawyerId: lawyerId,
        fileName: fileName,
        fileUrl: url,
        storagePath: storagePath,
        status: 'Pending',
        notes: notes,
        fileSize: fileSize,
        uploadedAt: DateTime.now(),
      );

      await _firestore.addDocument(caseId, doc);
      return true;
    } catch (e) {
      print('[DocumentProvider] Upload error: $e');
      _error = e.toString();
      return false;
    } finally {
      _uploading = false;
      _uploadProgress = 0;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(String caseId, String docId, String status) async {
    try {
      await _firestore.updateDocumentStatus(caseId, docId, status);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> deleteDocument({
    required String caseId,
    required String docId,
    required String storagePath,
  }) async {
    try {
      await _storage.deleteFile(storagePath);
      await _firestore.deleteDocument(caseId, docId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
