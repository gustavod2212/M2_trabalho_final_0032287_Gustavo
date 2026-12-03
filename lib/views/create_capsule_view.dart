import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/capsule_model.dart';
import '../viewmodels/capsule_viewmodel.dart';

class CreateCapsuleView extends StatefulWidget {
  final CapsuleModel? capsule;

  const CreateCapsuleView({super.key, this.capsule});

  @override
  State<CreateCapsuleView> createState() => _CreateCapsuleViewState();
}

class _CreateCapsuleViewState extends State<CreateCapsuleView> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();

  DateTime? unlockDate;
  bool saving = false;

  bool get editing => widget.capsule != null;

  @override
  void initState() {
    super.initState();

    final capsule = widget.capsule;

    if (capsule != null) {
      titleController.text = capsule.title;
      messageController.text = capsule.message;
      unlockDate = capsule.unlockDate;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: unlockDate ?? DateTime(now.year + 1, now.month, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() => unlockDate = selected);
    }
  }

  Future<void> saveCapsule() async {
    final title = titleController.text.trim();
    final message = messageController.text.trim();

    if (title.isEmpty || message.isEmpty || unlockDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final vm = context.read<CapsuleViewModel>();

      if (editing) {
        final old = widget.capsule!;

        await vm.updateCapsule(
          CapsuleModel(
            id: old.id,
            title: title,
            message: message,
            createdAt: old.createdAt,
            unlockDate: unlockDate!,
            imagePath: old.imagePath,
          ),
        );
      } else {
        await vm.addCapsule(
          title: title,
          message: message,
          unlockDate: unlockDate!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editing ? 'Cápsula atualizada!' : 'Cápsula criada!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Não foi possível salvar.')));
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar cápsula' : 'Nova cápsula')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.hourglass_bottom,
              size: 60,
              color: Color(0xFFD6B46A),
            ),
            const SizedBox(height: 20),
            Text(
              editing ? 'Revise sua mensagem' : 'Uma mensagem para o futuro',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE8C982),
              ),
            ),
            const SizedBox(height: 25),
            const Text('Título'),
            const SizedBox(height: 8),
            TextField(
              controller: titleController,
              maxLength: 60,
              decoration: const InputDecoration(hintText: 'Título da cápsula'),
            ),
            const SizedBox(height: 20),
            const Text('Mensagem'),
            const SizedBox(height: 8),
            TextField(
              controller: messageController,
              maxLines: 7,
              maxLength: 3000,
              decoration: const InputDecoration(
                hintText: 'Escreva sua carta...',
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: selectDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                unlockDate == null
                    ? 'Escolher data'
                    : '${unlockDate!.day}/${unlockDate!.month}/${unlockDate!.year}',
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: saving ? null : saveCapsule,
              child: saving
                  ? const CircularProgressIndicator()
                  : Text(editing ? 'Salvar alterações' : 'Guardar cápsula'),
            ),
          ],
        ),
      ),
    );
  }
}
