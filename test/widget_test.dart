import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_mikro_grid/pages/autentikasi/figma_welcome_page.dart';

void main() {
  // MyApp memerlukan Firebase.initializeApp(), sehingga yang diuji di sini
  // adalah halaman Welcome yang ditampilkan AuthGate saat belum login.
  testWidgets('Halaman Welcome menampilkan tombol Masuk dan Daftar',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: FigmaWelcomePage()));

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });
}
