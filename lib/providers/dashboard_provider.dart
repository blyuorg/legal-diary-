import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/hearing_model.dart';
import '../services/firestore_service.dart';

class DashboardProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  StreamSubscription<List<HearingModel>>? _hearingsSub;

  int _totalClients = 0;
  int _activeCases = 0;
  int _upcomingHearings = 0;
  List<HearingModel> _nextHearings = [];
  bool _loading = false;

  int get totalClients => _totalClients;
  int get activeCases => _activeCases;
  int get upcomingHearings => _upcomingHearings;
  List<HearingModel> get nextHearings => _nextHearings;
  bool get loading => _loading;

  void listenToUpcomingHearings(String lawyerId) {
    _hearingsSub?.cancel();
    _hearingsSub = _firestore.upcomingHearingsStream(lawyerId).listen(
      (list) {
        _nextHearings = list;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('upcomingHearings stream error: $e');
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _hearingsSub?.cancel();
    super.dispose();
  }

  Future<void> loadStats(String lawyerId) async {
    _loading = true;
    notifyListeners();
    try {
      final stats = await _firestore.getDashboardStats(lawyerId);
      _totalClients = stats['clients'] ?? 0;
      _activeCases = stats['activeCases'] ?? 0;
      _upcomingHearings = stats['upcomingHearings'] ?? 0;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh(String lawyerId) => loadStats(lawyerId);
}
