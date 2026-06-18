import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/profile_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();
  StreamSubscription<ProfileModel?>? _sub;

  ProfileModel? _profile;
  bool _loading = false;
  String? _error;

  ProfileModel? get profile => _profile;
  bool get loading => _loading;
  String? get error => _error;

  void listen(String uid) {
    _sub?.cancel();
    _sub = _db.profileStream(uid).listen(
      (p) {
        _profile = p;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> update(ProfileModel updated) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _db.updateProfile(updated);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadPhoto(String uid, String filePath) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final url = await _storage.uploadProfilePhoto(uid: uid, file: File(filePath));
      final base = _profile ??
          ProfileModel(
            uid: uid,
            name: '',
            email: '',
            phone: '',
            organization: '',
            location: '',
            licenseNumber: '',
            specialization: '',
          );
      await _db.updateProfile(base.copyWith(photoUrl: url));
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
