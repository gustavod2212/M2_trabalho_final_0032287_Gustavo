
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  final ImagePicker _imagePicker = ImagePicker();

  DateTime? unlockDate;
  bool saving = false;

  String? _imagePath;
  Uint8List? _imageBytes;
  String? _imageName;

  bool get editing => widget.capsule != null;

  @override
  void initState() {
    super.initState();

    final capsule = widget.capsule;
    if (capsule != null) {
      titleController.text = capsule.title;
      messageController.text = capsule.message;
      unlockDate = capsule.unlockDate;
      _imagePath = capsule.imagePath;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> selectImage() async {
    try {
      final XFile? selected = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (selected == null) {
        return;
      }

      final bytes = await selected.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imagePath = selected.path;
        _imageBytes = bytes;
        _imageName = selected.name;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Imagem selecionada com sucesso!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível acessar a imagem. '
            'Verifique a permissão e tente novamente.',
          ),
        ),
      );
    }
  }

  void removeImage() {
    setState(() {
      _imagePath = null;
      _imageBytes = null;
      _imageName = null;
    });
  }

  Future<void> selectDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: unlockDate ??
          DateTime(now.year + 1, now.month, now.day),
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
        const SnackBar(
          content: Text('Preencha todos os campos.'),
        ),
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
            imagePath: _imagePath,
          ),
        );
      } else {
        await vm.addCapsule(
          title: title,
          message: message,
          unlockDate: unlockDate!,
          imagePath: _imagePath,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editing ? 'Cápsula atualizada!' : 'Cápsula criada!',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto da cápsula',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        if (_imageBytes != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              _imageBytes!,
              width: double.infinity,
              height: 190,
              fit: BoxFit.cover,
            ),
          )
        else if (_imagePath != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.image_outlined,
                  color: Color(0xFFD6B46A),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Já existe uma imagem anexada. '
                    'Selecione outra para substituí-la.',
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            height: 130,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white24,
                style: BorderStyle.solid,
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 42,
                  color: Color(0xFFD6B46A),
                ),
                SizedBox(height: 8),
                Text('Nenhuma imagem selecionada'),
              ],
            ),
          ),

        if (_imageName != null) ...[
          const SizedBox(height: 8),
          Text(
            _imageName!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70),
          ),
        ],

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: saving ? null : selectImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _imagePath == null ? 'Escolher foto' : 'Trocar foto',
                ),
              ),
            ),
            if (_imagePath != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Remover imagem',
                onPressed: saving ? null : removeImage,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar cápsula' : 'Nova cápsula'),
      ),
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
              editing
                  ? 'Revise sua mensagem'
                  : 'Uma mensagem para o futuro',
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
              decoration: const InputDecoration(
                hintText: 'Título da cápsula',
              ),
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

            const SizedBox(height: 24),

            _buildImageSection(),

            const SizedBox(height: 25),

            OutlinedButton.icon(
              onPressed: saving ? null : selectDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                unlockDate == null
                    ? 'Escolher data'
                    : '${unlockDate!.day}/${unlockDate!.month}/${unlockDate!.year}',
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saving ? null : saveCapsule,
                child: saving
                    ? const CircularProgressIndicator()
                    : Text(
                        editing
                            ? 'Salvar alterações'
                            : 'Guardar cápsula',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
