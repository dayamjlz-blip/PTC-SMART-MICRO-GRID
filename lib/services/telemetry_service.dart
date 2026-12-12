import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/telemitry_model.dart';

/// Membaca telemetri dari ESP32 dan menulis perintah kontrol
/// lewat Firebase Realtime Database.
class TelemetryService {
  TelemetryService._();
  static final TelemetryService instance = TelemetryService._();

  // Database berada di region Singapura, URL ditulis eksplisit.
  static const String databaseUrl =
      'https://sistem-smart-micro-grid-surya-default-rtdb.asia-southeast1.firebasedatabase.app';

  final FirebaseDatabase _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  );

  Stream<Telemetri>? _shared;

  /// Data telemetri terakhir yang diterima (untuk nilai awal halaman).
  Telemetri? latest;

  /// Satu stream bersama untuk seluruh halaman.
  Stream<Telemetri> get telemetriStream => _shared ??= watchTelemetri();

  DatabaseReference get _telemetri => _db.ref('telemetri');
  DatabaseReference get _kontrol => _db.ref('kontrol');

  /// Mengalirkan telemetri terbaru. Data juga dikirim ulang tiap 5 detik
  /// agar status online/offline ESP32 ikut diperbarui.
  Stream<Telemetri> watchTelemetri() {
    late StreamController<Telemetri> controller;
    StreamSubscription<DatabaseEvent>? sub;
    Timer? timer;
    Telemetri? last;

    controller = StreamController<Telemetri>.broadcast(
      onListen: () {
        sub = _telemetri.onValue.listen(
          (event) {
            final v = event.snapshot.value;
            if (v is Map) {
              last = Telemetri.fromMap(v);
              latest = last;
              controller.add(last!);
            }
          },
          onError: controller.addError,
        );
        timer = Timer.periodic(const Duration(seconds: 5), (_) {
          if (last != null) controller.add(last!);
        });
      },
      onCancel: () {
        sub?.cancel();
        timer?.cancel();
      },
    );
    return controller.stream;
  }

  Stream<Kontrol> watchKontrol() {
    return _kontrol.onValue.map((event) {
      final v = event.snapshot.value;
      return v is Map ? Kontrol.fromMap(v) : Kontrol.awal;
    });
  }

  /// Mode AUTO: EMS di ESP32 yang mengatur relay.
  Future<void> setAuto() => _kontrol.update({'mode_operasi': 'AUTO'});

  /// Mode MANUAL: relay disalin dari kondisi saat ini agar tidak
  /// berubah mendadak ketika mode berpindah.
  Future<void> setManual({required bool kipas, required bool lampu}) {
    return _kontrol.update({
      'mode_operasi': 'MANUAL',
      'relay_kipas': kipas ? 1 : 0,
      'relay_lampu': lampu ? 1 : 0,
    });
  }

  Future<void> setRelayKipas(bool on) =>
      _kontrol.update({'relay_kipas': on ? 1 : 0});

  Future<void> setRelayLampu(bool on) =>
      _kontrol.update({'relay_lampu': on ? 1 : 0});
}
