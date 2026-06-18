import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/case_model.dart';
import '../services/firestore_service.dart';

class CaseProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  StreamSubscription<List<CaseModel>>? _sub;

  final Map<String, CaseModel> _caseByClientId = {};
  List<CaseModel> _allCases = [];
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;
  List<CaseModel> get allCases => _allCases;

  void listenToAllCases(String lawyerId) {
    _sub?.cancel();
    _sub = _firestore.allCasesStream(lawyerId).listen(
      (list) {
        _allCases = list;
        _caseByClientId.clear();
        for (final c in list) {
          _caseByClientId[c.clientId] = c;
        }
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

  Stream<CaseModel?> caseStreamForClient(String clientId, String lawyerId) {
    return _firestore.caseStream(clientId, lawyerId);
  }

  CaseModel? getCaseForClient(String clientId) => _caseByClientId[clientId];

  Future<String?> addCase(CaseModel c) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final id = await _firestore.addCase(c);
      return id;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCase(CaseModel c) async {
    _loading = true;
    notifyListeners();
    try {
      await _firestore.updateCase(c);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStage(String caseId, String stage) async {
    try {
      await _firestore.updateCaseStage(caseId, stage);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
