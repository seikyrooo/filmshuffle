import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../theme.dart';

class ProfileDropdown extends ConsumerWidget {
  const ProfileDropdown(this.account, {super.key});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<void>(
    tooltip: 'Akun ${account.email}',
    position: PopupMenuPosition.under,
    itemBuilder: (_) => [
      PopupMenuItem(
        enabled: false,
        child: Text(
          account.email,
          style: const TextStyle(color: Palette.muted),
        ),
      ),
      PopupMenuItem(
        onTap: () => Navigator.pushNamed(context, Paths.favorites),
        child: const Text('Favorit'),
      ),
      PopupMenuItem(
        onTap: () => ref.read(authServiceProvider)?.signOut(),
        child: const Text('Keluar'),
      ),
    ],
    child: CircleAvatar(
      backgroundColor: Palette.line,
      child: ExcludeSemantics(
        child: Text(
          account.email.isEmpty ? '?' : account.email[0].toUpperCase(),
          style: const TextStyle(
            color: Palette.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
