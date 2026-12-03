
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/capsule_viewmodel.dart';
import '../widgets/capsule_image.dart';
import 'create_capsule_view.dart';

class CapsuleDetailView extends StatelessWidget {
  final String capsuleId;

  const CapsuleDetailView({
    super.key,
    required this.capsuleId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CapsuleViewModel>(
      builder: (context, viewModel, child) {
        final matching = viewModel.capsules.where(
          (item) => item.id == capsuleId,
        );

        final capsule = matching.isEmpty ? null : matching.first;

        if (capsule == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Cápsula')),
            body: const Center(
              child: Text('Cápsula não encontrada.'),
            ),
          );
        }

        final unlocked = capsule.isUnlocked;
        final hasImage = capsule.imagePath != null &&
            capsule.imagePath!.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Sua memória'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Icon(
                    unlocked
                        ? Icons.mark_email_read
                        : Icons.lock_clock,
                    size: 85,
                    color: const Color(0xFFD6B46A),
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: Text(
                    unlocked
                        ? 'O momento chegou.'
                        : 'O futuro ainda está guardado.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFE8C982),
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  capsule.title,
                  style: const TextStyle(
                    fontSize: 25,
                    color: Color(0xFFE8C982),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Criada em: '
                  '${capsule.createdAt.day}/'
                  '${capsule.createdAt.month}/'
                  '${capsule.createdAt.year}',
                  style: const TextStyle(color: Colors.white54),
                ),

                Text(
                  'Abertura: '
                  '${capsule.unlockDate.day}/'
                  '${capsule.unlockDate.month}/'
                  '${capsule.unlockDate.year}',
                  style: const TextStyle(color: Colors.white54),
                ),

                if (hasImage) ...[
                  const SizedBox(height: 25),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: CapsuleImage(
                      imagePath: capsule.imagePath!,
                      height: 230,
                      width: double.infinity,
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1F2D),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0x55D6B46A),
                    ),
                  ),
                  child: unlocked
                      ? Text(
                          capsule.message,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.8,
                            color: Colors.white,
                          ),
                        )
                      : const Column(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              color: Color(0xFFD6B46A),
                              size: 38,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Esta mensagem está protegida '
                              'até a data de abertura.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                ),

                const SizedBox(height: 30),

                if (!unlocked)
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateCapsuleView(
                            capsule: capsule,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar cápsula'),
                  ),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    minimumSize: const Size(
                      double.infinity,
                      50,
                    ),
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: const Color(0xFF1A1F2D),
                        title: const Text('Excluir cápsula?'),
                        content: const Text(
                          'Esta ação não poderá ser desfeita.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext, false);
                            },
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext, true);
                            },
                            child: const Text(
                              'Excluir',
                              style: TextStyle(
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && context.mounted) {
                      await context
                          .read<CapsuleViewModel>()
                          .deleteCapsule(capsule.id);

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir cápsula'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
