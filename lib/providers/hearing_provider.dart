import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/hearing_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class HearingProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  final NotificationService _notifications = NotificationService();
  StreamSubscription<List<HearingModel>>? _sub;

  List<HearingModel> _hearings = [];
  bool _loading = false;
  String? _error;

  List<HearingModel> get hearings => _hearings;
  bool get loading => _loading;
  String? get error => _error;

  void listenToHearings(String lawyerId) {
    _sub?.cancel();
    _sub = _firestore.hearingsStream(lawyerId).listen(
      (list) {
        _hearings = list;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Stream<List<HearingModel>> hearingsStreamForCase(String caseId, String lawyerId) {
    return _firestore.caseHearingsStream(caseId, lawyerId);
  }

  Future<bool> addHearing(HearingModel h) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final id = await _firestore.addHearing(h);
      await _notifications.scheduleHearingReminder(
        hearingId: id,
        clientName: h.clientName,
        purpose: h.purpose,
        hearingDate: h.hearingDate,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> markComplete(String hearingId, bool completed) async {
    try {
      await _firestore.markHearingComplete(hearingId, completed);
      if (completed) {
        await _notifications.cancelReminder(hearingId);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> deleteHearing(String hearingId) async {
    try {
      await _firestore.deleteHearing(hearingId);
      await _notifications.cancelReminder(hearingId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  List<HearingModel> get upcoming {
    final now = DateTime.now();
    return _hearings
        .where((h) => !h.isCompleted && h.hearingDate.isAfter(now))
        .toList();
  }
}
