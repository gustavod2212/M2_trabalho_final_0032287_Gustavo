import 'package:flutter/material.dart';

import '../models/capsule_model.dart';

class CapsuleCard extends StatelessWidget {
  final CapsuleModel capsule;
  final VoidCallback onTap;

  const CapsuleCard({super.key, required this.capsule, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unlocked = capsule.isUnlocked;

    return Card(
      color: const Color(0xFF1A1F2D),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0x33D6B46A)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFD6B46A),
          child: Icon(
            unlocked ? Icons.lock_open : Icons.lock_outline,
            color: const Color(0xFF10131C),
          ),
        ),
        title: Text(
          capsule.title,
          style: const TextStyle(
            color: Color(0xFFE8C982),
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            unlocked
                ? 'Disponível para abrir'
                : 'Abre em ${capsule.unlockDate.day.toString().padLeft(2, '0')}/${capsule.unlockDate.month.toString().padLeft(2, '0')}/${capsule.unlockDate.year}',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Color(0xFFD6B46A),
          size: 17,
        ),
      ),
    );
  }
}
