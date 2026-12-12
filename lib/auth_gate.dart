import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'navigation/main_navigation.dart';
import 'pages/autentikasi/figma_welcome_page.dart';
import 'state/account_state.dart';

/// Menentukan halaman awal berdasarkan status login Firebase.
/// Login/registrasi/logout cukup mengubah status; tidak ada Navigator manual.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb.User?>(
      stream: fb.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          // Profil bisa tiba sesaat setelah status login berubah.
          final user = context.watch<AccountState>().currentUser;
          if (user == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return MainNavigation(account: user);
        }
        return const FigmaWelcomePage();
      },
    );
  }
}
