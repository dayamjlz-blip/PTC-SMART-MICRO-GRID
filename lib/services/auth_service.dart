import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:smart_mikro_grid/models/user.dart';

class AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Normalisasi role dari Firestore ('admin'/'pengguna') ke format UI ('Admin'/'Pengguna')
  String _normalizeRole(String? rawRole, String email) {
    final clean = (rawRole ?? '').trim().toLowerCase();
    if (clean == 'admin') return 'Admin';
    if (clean == 'pengguna') return 'Pengguna';
    return email.toLowerCase().contains('admin') ? 'Admin' : 'Pengguna';
  }

  /// Login dengan Email & Password via Firebase Auth + ambil role dari Firestore 'users'
  Future<User> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Gagal mendapatkan data sesi pengguna.');
      }

      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      final data = doc.data();

      final nama = (data?['nama'] ??
              data?['name'] ??
              fbUser.displayName ??
              email.split('@').first)
          .toString();
      final role = _normalizeRole(data?['role']?.toString(), email);

      return User(
        name: nama,
        email: fbUser.email ?? email.trim(),
        password: '',
        role: role,
      );
    } on fb_auth.FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Registrasi akun baru -> otomatis role 'pengguna' di Firestore & langsung aktif sesi
  Future<User> registerPengguna({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final cleanNama = nama.trim();
      final cleanEmail = email.trim();

      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Pendaftaran gagal membuat akun.');
      }

      await fbUser.updateDisplayName(cleanNama);

      await _firestore.collection('users').doc(fbUser.uid).set({
        'uid': fbUser.uid,
        'nama': cleanNama,
        'email': cleanEmail,
        'role': 'pengguna',
        'created_at': FieldValue.serverTimestamp(),
      });

      return User(
        name: cleanNama,
        email: cleanEmail,
        password: '',
        role: 'Pengguna',
      );
    } on fb_auth.FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Keluar dari sesi Firebase Auth
  Future<void> logout() async {
    await _auth.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah!';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan login. Coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Koneksi internet terputus. Periksa jaringan Anda.';
      default:
        return 'Terjadi kesalahan autentikasi ($code).';
    }
  }
}
