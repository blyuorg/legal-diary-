import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_model.dart';
import '../models/case_model.dart';
import '../models/hearing_model.dart';
import '../models/document_model.dart';
import '../models/profile_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ──────────── CLIENTS ────────────

  Stream<List<ClientModel>> clientsStream(String lawyerId) {
    return _db
        .collection(AppConstants.colClients)
        .where('lawyerId', isEqualTo: lawyerId)
        .snapshots()
        .map((s) {
          final list = s.docs.map(ClientModel.fromDoc).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<String> addClient(ClientModel client) async {
    final ref = await _db.collection(AppConstants.colClients).add(client.toMap());
    return ref.id;
  }

  Future<void> updateClient(ClientModel client) async {
    await _db.collection(AppConstants.colClients).doc(client.id).update(client.toMap());
  }

  Future<void> deleteClient(String clientId, String lawyerId) async {
    final batch = _db.batch();

    final cases = await _db
        .collection(AppConstants.colCases)
        .where('clientId', isEqualTo: clientId)
        .where('lawyerId', isEqualTo: lawyerId)
        .get();
    for (final doc in cases.docs) {
      batch.delete(doc.reference);
    }

    final hearings = await _db
        .collection(AppConstants.colHearings)
        .where('clientId', isEqualTo: clientId)
        .where('lawyerId', isEqualTo: lawyerId)
        .get();
    for (final doc in hearings.docs) {
      batch.delete(doc.reference);
    }

    final documents = await _db
        .collection(AppConstants.colDocuments)
        .where('clientId', isEqualTo: clientId)
        .where('lawyerId', isEqualTo: lawyerId)
        .get();
    for (final doc in documents.docs) {
      batch.delete(doc.reference);
    }

    batch.delete(_db.collection(AppConstants.colClients).doc(clientId));
    await batch.commit();
  }

  // ──────────── CASES ────────────

  Stream<CaseModel?> caseStream(String clientId, String lawyerId) {
    return _db
        .collection(AppConstants.colCases)
        .where('clientId', isEqualTo: clientId)
        .where('lawyerId', isEqualTo: lawyerId)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : CaseModel.fromDoc(s.docs.first));
  }

  Stream<List<CaseModel>> allCasesStream(String lawyerId) {
    return _db
        .collection(AppConstants.colCases)
        .where('lawyerId', isEqualTo: lawyerId)
        .snapshots()
        .map((s) => s.docs.map(CaseModel.fromDoc).toList());
  }

  Future<String> addCase(CaseModel c) async {
    final ref = await _db.collection(AppConstants.colCases).add(c.toMap());
    return ref.id;
  }

  Future<void> updateCase(CaseModel c) async {
    await _db.collection(AppConstants.colCases).doc(c.id).update(c.toMap());
  }

  Future<void> updateCaseStage(String caseId, String stage) async {
    await _db.collection(AppConstants.colCases).doc(caseId).update({
      'currentStage': stage,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ──────────── HEARINGS ────────────

  Stream<List<HearingModel>> hearingsStream(String lawyerId) {
    return _db
        .collection(AppConstants.colHearings)
        .where('lawyerId', isEqualTo: lawyerId)
        .snapshots()
        .map((s) {
      final list = s.docs.map(HearingModel.fromDoc).toList();
      list.sort((a, b) => a.hearingDate.compareTo(b.hearingDate));
      return list;
    });
  }

  Stream<List<HearingModel>> caseHearingsStream(String caseId, String lawyerId) {
    return _db
        .collection(AppConstants.colHearings)
        .where('caseId', isEqualTo: caseId)
        .where('lawyerId', isEqualTo: lawyerId)
        .snapshots()
        .map((s) {
      final list = s.docs.map(HearingModel.fromDoc).toList();
      list.sort((a, b) => a.hearingDate.compareTo(b.hearingDate));
      return list;
    });
  }

  Future<String> addHearing(HearingModel h) async {
    final ref = await _db.collection(AppConstants.colHearings).add(h.toMap());
    return ref.id;
  }

  Future<void> updateHearing(HearingModel h) async {
    await _db.collection(AppConstants.colHearings).doc(h.id).update(h.toMap());
  }

  Future<void> markHearingComplete(String hearingId, bool completed) async {
    await _db.collection(AppConstants.colHearings).doc(hearingId).update({
      'isCompleted': completed,
    });
  }

  Future<void> deleteHearing(String hearingId) async {
    await _db.collection(AppConstants.colHearings).doc(hearingId).delete();
  }

  // ──────────── DOCUMENTS (subcollection: cases/{caseId}/documents) ────────────

  Stream<List<DocumentModel>> documentsStream(String caseId) {
    return _db
        .collection(AppConstants.colCases)
        .doc(caseId)
        .collection(AppConstants.colDocuments)
        .snapshots()
        .map((s) {
          final list = s.docs.map(DocumentModel.fromDoc).toList();
          list.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
          return list;
        });
  }

  Future<String> addDocument(String caseId, DocumentModel doc) async {
    final ref = await _db
        .collection(AppConstants.colCases)
        .doc(caseId)
        .collection(AppConstants.colDocuments)
        .add(doc.toMap());
    return ref.id;
  }

  Future<void> updateDocumentStatus(String caseId, String docId, String status) async {
    await _db
        .collection(AppConstants.colCases)
        .doc(caseId)
        .collection(AppConstants.colDocuments)
        .doc(docId)
        .update({'status': status});
  }

  Future<void> deleteDocument(String caseId, String docId) async {
    await _db
        .collection(AppConstants.colCases)
        .doc(caseId)
        .collection(AppConstants.colDocuments)
        .doc(docId)
        .delete();
  }

  // ──────────── DASHBOARD ────────────

  Future<Map<String, int>> getDashboardStats(String lawyerId) async {
    final clients = await _db
        .collection(AppConstants.colClients)
        .where('lawyerId', isEqualTo: lawyerId)
        .count()
        .get();

    // Filter currentStage in Dart to avoid requiring a composite Firestore index.
    final casesSnap = await _db
        .collection(AppConstants.colCases)
        .where('lawyerId', isEqualTo: lawyerId)
        .get();
    final activeCaseCount =
        casesSnap.docs.where((d) => d['currentStage'] != 'Case Closed').length;

    // Filter isCompleted + hearingDate in Dart to avoid a composite index.
    final now = DateTime.now();
    final hearingsSnap = await _db
        .collection(AppConstants.colHearings)
        .where('lawyerId', isEqualTo: lawyerId)
        .get();
    final upcomingCount = hearingsSnap.docs.where((d) {
      final completed = d['isCompleted'] as bool? ?? false;
      final date = (d['hearingDate'] as Timestamp?)?.toDate();
      return !completed && date != null && date.isAfter(now);
    }).length;

    return {
      'clients': clients.count ?? 0,
      'activeCases': activeCaseCount,
      'upcomingHearings': upcomingCount,
    };
  }

  Stream<List<HearingModel>> upcomingHearingsStream(String lawyerId, {int limit = 5}) {
    return _db
        .collection(AppConstants.colHearings)
        .where('lawyerId', isEqualTo: lawyerId)
        .snapshots()
        .map((s) {
          final now = DateTime.now();
          final list = s.docs
              .map(HearingModel.fromDoc)
              .where((h) => !h.isCompleted && h.hearingDate.isAfter(now))
              .toList();
          list.sort((a, b) => a.hearingDate.compareTo(b.hearingDate));
          return list.take(limit).toList();
        });
  }

  // ──────────── PROFILE ────────────

  Stream<ProfileModel?> profileStream(String uid) {
    return _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .snapshots()
        .map((s) => s.exists ? ProfileModel.fromDoc(s) : null);
  }

  Future<void> updateProfile(ProfileModel profile) async {
    await _db.collection(AppConstants.colUsers).doc(profile.uid).set(
      profile.toMap(),
      SetOptions(merge: true),
    );
  }

  // ──────────── CLEAR USER DATA ────────────

  Future<void> clearAllUserData(String lawyerId) async {
    for (final col in [
      AppConstants.colClients,
      AppConstants.colCases,
      AppConstants.colHearings,
      AppConstants.colDocuments,
    ]) {
      var snap = await _db
          .collection(col)
          .where('lawyerId', isEqualTo: lawyerId)
          .get();
      while (snap.docs.isNotEmpty) {
        final batch = _db.batch();
        for (final doc in snap.docs.take(500)) {
          batch.delete(doc.reference);
        }
        await batch.commit();
        if (snap.docs.length <= 500) break;
        snap = await _db
            .collection(col)
            .where('lawyerId', isEqualTo: lawyerId)
            .get();
      }
    }
  }

}
