import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../viewmodels/capsule_viewmodel.dart';
import '../widgets/capsule_card.dart';
import 'create_capsule_view.dart';
import 'capsule_detail_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta'),
          content: const Text('Deseja realmente sair do Chronos?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await AuthService().logout();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível sair da conta. Tente novamente.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CapsuleViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'CHRONOS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: Color(0xFFE8C982),
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: viewModel.loadCapsules,
                icon: const Icon(Icons.refresh),
                tooltip: 'Atualizar',
              ),
              IconButton(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                tooltip: 'Sair da conta',
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.loadCapsules,
            color: const Color(0xFFD6B46A),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF292C3A), Color(0xFF171B27)],
                    ),
                    border: Border.all(color: const Color(0x55D6B46A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.hourglass_empty,
                        color: Color(0xFFD6B46A),
                        size: 38,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'O tempo guarda histórias.',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE8C982),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Escreva hoje aquilo que deseja reencontrar no futuro.',
                        style: TextStyle(color: Colors.white70, height: 1.5),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '"${viewModel.dailyQuote}"',
                        style: const TextStyle(
                          color: Color(0xFFE8C982),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'MINHAS CÁPSULAS',
                  style: TextStyle(
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE8C982),
                  ),
                ),
                const SizedBox(height: 18),
                if (viewModel.status == CapsuleStatus.loading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD6B46A),
                      ),
                    ),
                  )
                else if (viewModel.status == CapsuleStatus.error)
                  Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 45,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        viewModel.errorMessage ?? 'Erro ao carregar.',
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: viewModel.loadCapsules,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  )
                else if (viewModel.status == CapsuleStatus.empty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 35),
                    child: Column(
                      children: [
                        Icon(
                          Icons.mark_email_unread_outlined,
                          color: Color(0xFFD6B46A),
                          size: 55,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Sua história começa aqui.',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Você ainda não criou nenhuma cápsula.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  )
                else
                  ...viewModel.capsules.map(
                    (capsule) => CapsuleCard(
                      capsule: capsule,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CapsuleDetailView(capsuleId: capsule.id),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFFD6B46A),
            foregroundColor: const Color(0xFF10131C),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateCapsuleView()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Nova cápsula'),
          ),
        );
      },
    );
  }
}
