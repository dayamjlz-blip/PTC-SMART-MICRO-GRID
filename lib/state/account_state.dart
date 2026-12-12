import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import '../messaging/messaging_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AccountState extends ChangeNotifier {
  AccountState({AuthService? auth, ProfileService? profiles})
      : _auth = auth ?? AuthService(),
        _profiles = profiles ?? ProfileService();

  final AuthService _auth;
  final ProfileService _profiles;
  final List<String> _activities = [];

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<String> get activities => List.unmodifiable(_activities);

  /// Dipanggil sebelum runApp() agar sesi Firebase yang masih aktif
  /// langsung memiliki data profil.
  Future<void> restoreSession() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return;
    _currentUser = await _loadProfile(fbUser);
    _saveDeviceToken(fbUser.uid);
  }

  Future<User> _loadProfile(fb.User fbUser) async {
    try {
      final profile = await _profiles.get(fbUser.uid);
      if (profile != null) return profile;
    } catch (_) {}
    final email = fbUser.email ?? '-';
    return User(name: email, email: email, role: 'Pengguna');
  }

  Future<void> _saveDeviceToken(String uid) async {
    final token = await getDeviceToken();
    if (token == null) return;
    try {
      await _profiles.update(uid, {'fcmToken': token});
    } catch (_) {}
  }

  /// Mengembalikan null jika berhasil, atau pesan kesalahan.
  Future<String?> register(User profile, String password) async {
    try {
      final fbUser = await _auth.register(profile.email, password);
      await _profiles.save(fbUser.uid, profile);
      _currentUser = profile;
      _addActivity('Registrasi akun baru (${profile.email})');
      notifyListeners();
      _saveDeviceToken(fbUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      await _auth.logout();
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final fbUser = await _auth.login(email, password);
      _currentUser = await _loadProfile(fbUser);
      _addActivity('Login berhasil ($email)');
      notifyListeners();
      _saveDeviceToken(fbUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<void> logout() async {
    final email = _currentUser?.email;
    await _auth.logout();
    _addActivity('Logout ($email)');
    _currentUser = null;
    notifyListeners();
  }

  /// State lokal diperbarui dulu; penulisan Firestore tidak di-await
  /// supaya tampilan tidak tertahan saat offline.
  void updateName(String name) {
    final current = _currentUser;
    final uid = _auth.currentUser?.uid;
    if (current == null || uid == null) return;
    _currentUser = current.copyWith(name: name);
    _addActivity('Profil diperbarui');
    notifyListeners();
    _profiles.update(uid, {'name': name}).catchError(
      (Object e) => debugPrint('Gagal menyimpan profil: $e'),
    );
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) _activities.removeLast();
  }
}
