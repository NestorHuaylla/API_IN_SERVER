import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';

class UserGreeting extends ConsumerWidget {
  final Color color;

  const UserGreeting({super.key, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final displayName = _displayName(authState.userName, authState.userEmail);

    return Text(
      '¡HOLA!  $displayName',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, fontSize: 25, fontWeight: FontWeight.w900),
    );
  }
}

String _displayName(String? userName, String? userEmail) {
  final rawName = userName?.trim();
  if (rawName != null && rawName.isNotEmpty) {
    return _cleanName(rawName);
  }

  final email = userEmail?.trim();
  if (email != null && email.isNotEmpty) {
    return _cleanName(email.split('@').first);
  }

  return 'Usuario';
}

String _cleanName(String value) {
  final firstName = value
      .replaceAll(RegExp(r'[._-]+'), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .first;

  if (firstName.isEmpty) return 'Usuario';

  return firstName[0].toUpperCase() + firstName.substring(1).toLowerCase();
}
