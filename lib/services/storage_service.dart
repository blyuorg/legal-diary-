import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  // Use the default instance — bucket is read from google-services.json.
  // If uploads return 404, go to Firebase Console → Storage → Get started to
  // provision the bucket.
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Storage path: cases/{caseId}/documents/{fileName}
  String getDocumentStoragePath({required String caseId, required String fileName}) {
    return 'cases/$caseId/documents/$fileName';
  }

  /// Initiates an UploadTask for the PDF file.
  UploadTask uploadPdf({
    required String caseId,
    required File file,
    required String fileName,
  }) {
    final path = getDocumentStoragePath(caseId: caseId, fileName: fileName);
    print('[StorageService] Uploading to: $path');
    return _storage
        .ref(path)
        .putFile(file, SettableMetadata(contentType: 'application/pdf'));
  }

  /// Deletes a file using its exact storage path as stored in Firestore.
  Future<void> deleteFile(String storagePath) async {
    if (storagePath.isEmpty) return;
    try {
      await _storage.ref(storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        print('[StorageService] File already gone: $storagePath');
        return;
      }
      rethrow;
    }
  }

  /// Uploads profile photo.
  Future<String> uploadProfilePhoto({
    required String uid,
    required File file,
  }) async {
    final ref = _storage.ref('profile_pictures/$uid.jpg');
    final snapshot = await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return snapshot.ref.getDownloadURL();
  }
}
