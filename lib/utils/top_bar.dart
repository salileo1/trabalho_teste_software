import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:redline_motors/app.dart';
import 'package:redline_motors/utils/auth_utils.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onAdd;
  const TopBar({required this.onAdd, super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: false,
      titleSpacing: 16,
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      title: Row(
        children: [
          Text('Leonardo cars'),
          const Spacer(),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Cadastrar carro'),
            style: FilledButton.styleFrom(
                backgroundColor: RedlineApp.brandRed,
                foregroundColor: Colors.white),
          ),
          const SizedBox(width: 16),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Sair',
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
          },
          icon: const Icon(Icons.logout),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}
