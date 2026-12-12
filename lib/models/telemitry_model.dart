/// Data telemetri dari ESP32 (node `telemetri` di Realtime Database).
class Telemetri {
  final double panelPowerW; // p_panel_mw / 1000
  final double panelVolt; // v_panel
  final double panelCurrentMa; // i_panel_ma
  final double socPercent; // soc
  final double batteryVolt; // v_bat
  final double batteryCurrentMa; // i_bat_ma
  final double lightPercent; // cahaya
  final double airTempC; // suhu
  final double pPredW; // p_pred_mw / 1000
  final bool kipasOn; // kipas (kondisi relay sebenarnya)
  final bool lampuOn; // lampu (kondisi relay sebenarnya)
  final String modeOperasi; // AUTO / MANUAL
  final String alasanEms;
  final String statusAi;
  final int ts; // epoch detik dari ESP32
  final String waktuServer;

  const Telemetri({
    required this.panelPowerW,
    required this.panelVolt,
    required this.panelCurrentMa,
    required this.socPercent,
    required this.batteryVolt,
    required this.batteryCurrentMa,
    required this.lightPercent,
    required this.airTempC,
    required this.pPredW,
    required this.kipasOn,
    required this.lampuOn,
    required this.modeOperasi,
    required this.alasanEms,
    required this.statusAi,
    required this.ts,
    required this.waktuServer,
  });

  /// Nilai awal sebelum data pertama tiba.
  static const Telemetri kosong = Telemetri(
    panelPowerW: 0,
    panelVolt: 0,
    panelCurrentMa: 0,
    socPercent: 0,
    batteryVolt: 0,
    batteryCurrentMa: 0,
    lightPercent: 0,
    airTempC: 0,
    pPredW: 0,
    kipasOn: false,
    lampuOn: false,
    modeOperasi: 'AUTO',
    alasanEms: '',
    statusAi: '-',
    ts: 0,
    waktuServer: '-',
  );

  static double _d(Object? v) => v is num ? v.toDouble() : 0;
  static bool _b(Object? v) => v == true || v == 1;

  factory Telemetri.fromMap(Map<dynamic, dynamic> m) {
    return Telemetri(
      panelPowerW: _d(m['p_panel_mw']) / 1000,
      panelVolt: _d(m['v_panel']),
      panelCurrentMa: _d(m['i_panel_ma']),
      socPercent: _d(m['soc']),
      batteryVolt: _d(m['v_bat']),
      batteryCurrentMa: _d(m['i_bat_ma']),
      lightPercent: _d(m['cahaya']),
      airTempC: _d(m['suhu']),
      pPredW: _d(m['p_pred_mw']) / 1000,
      kipasOn: _b(m['kipas']),
      lampuOn: _b(m['lampu']),
      modeOperasi: (m['mode_operasi'] as String?) ?? 'AUTO',
      alasanEms: (m['alasan_ems'] as String?) ?? '',
      statusAi: (m['status_ai'] as String?) ?? '-',
      ts: m['ts'] is num ? (m['ts'] as num).toInt() : 0,
      waktuServer: (m['waktu_server'] as String?) ?? '-',
    );
  }

  /// ESP32 dianggap online bila data terakhir kurang dari 30 detik lalu.
  bool get isOnline {
    if (ts == 0) return false;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (now - ts).abs() < 30;
  }

  bool get isSafeFallback => statusAi == 'SAFE_FALLBACK';
}

/// Perintah kontrol (node `kontrol`).
class Kontrol {
  final String modeOperasi;
  final bool relayKipas;
  final bool relayLampu;

  const Kontrol({
    required this.modeOperasi,
    required this.relayKipas,
    required this.relayLampu,
  });

  static const Kontrol awal =
      Kontrol(modeOperasi: 'AUTO', relayKipas: false, relayLampu: false);

  factory Kontrol.fromMap(Map<dynamic, dynamic> m) => Kontrol(
        modeOperasi: (m['mode_operasi'] as String?) ?? 'AUTO',
        relayKipas: m['relay_kipas'] == 1 || m['relay_kipas'] == true,
        relayLampu: m['relay_lampu'] == 1 || m['relay_lampu'] == true,
      );

  bool get isAuto => modeOperasi.toUpperCase() == 'AUTO';
}
