# Langkah menjalankan integrasi Firebase (Praktikum 10)

Kode sudah disesuaikan. Yang tidak bisa saya buat dari sini (karena butuh akun Google Anda)
adalah koneksi ke project Firebase. Lakukan berurutan di folder root proyek:

1. Firebase Console: buat project, aktifkan Authentication > Email/Password,
   buat Firestore Database (production mode).
2. Terminal:
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutter pub add firebase_messaging
   (firebase_core, firebase_auth, cloud_firestore, firebase_database, provider sudah ada di pubspec Anda)
   flutterfire configure      (pilih project dan platform Android)
   flutter pub get
   -> membuat lib/firebase_options.dart dan android/app/google-services.json
3. Package Android Anda: com.example.smart_micro_grid (applicationId). Pastikan itu yang
   terdaftar saat flutterfire configure.
4. Firestore > Rules: tempel isi file firestore.rules, lalu Publish.
5. flutter run, daftar akun baru, tambah catatan.
6. Jadikan akun Admin: Firebase Console > Firestore > users/{uid} > ubah field role
   menjadi "Admin" (role tidak bisa diubah dari aplikasi).

## Realtime Database (data ESP32)
- Beranda Admin dan Pengguna membaca node `telemetri` secara realtime.
- Admin mengirim perintah ke node `kontrol`:
  mode_operasi = "AUTO" / "MANUAL", relay_kipas = 0/1, relay_lampu = 0/1.
- Pastikan firmware ESP32 menjalankan relay sesuai nilai `kontrol` saat mode MANUAL.
- URL database ditulis eksplisit di lib/services/telemetry_service.dart (region Singapura).
- Node `riwayat` belum disambungkan.
