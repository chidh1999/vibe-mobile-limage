import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/vault/presentation/providers/vault_auth_provider.dart';
import '../../features/vault/presentation/screens/login_screen.dart';
import '../../features/vault/presentation/screens/vault_gallery_screen.dart';

/// Routes between auth and the main vault based on session state.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<VaultAuthProvider>();
    if (auth.isUnlocked) {
      return const VaultGalleryScreen();
    }
    return const LoginScreen();
  }
}
