import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';

class ClientProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  StreamSubscription<List<ClientModel>>? _sub;

  List<ClientModel> _clients = [];
  bool _loading = false;
  String? _error;

  List<ClientModel> get clients => _clients;
  bool get loading => _loading;
  String? get error => _error;

  void listenToClients(String lawyerId) {
    _sub?.cancel();
    _sub = _firestore.clientsStream(lawyerId).listen(
      (list) {
        _clients = list;
        _error = null;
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

  List<ClientModel> filtered({String query = '', String caseType = ''}) {
    return _clients.where((c) {
      final matchName =
          query.isEmpty || c.name.toLowerCase().contains(query.toLowerCase());
      final matchType = caseType.isEmpty || c.caseType == caseType;
      return matchName && matchType;
    }).toList();
  }

  Future<String?> addClient(ClientModel client) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final id = await _firestore.addClient(client);
      return id;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateClient(ClientModel client) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _firestore.updateClient(client);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteClient(String clientId, String lawyerId) async {
    _loading = true;
    notifyListeners();
    try {
      await _firestore.deleteClient(clientId, lawyerId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  ClientModel? getById(String id) {
    try {
      return _clients.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
