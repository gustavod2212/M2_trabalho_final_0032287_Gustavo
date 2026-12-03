
import 'package:flutter_test/flutter_test.dart';
import 'package:chronos/models/capsule_model.dart';

void main() {
  group('CapsuleModel', () {
    test('cápsula deve estar desbloqueada após sua data', () {
      final capsule = CapsuleModel(
        id: '1',
        title: 'Carta futura',
        message: 'Olá, eu do futuro!',
        createdAt: DateTime(2026, 1, 1),
        unlockDate: DateTime(2020, 1, 1),
      );

      expect(capsule.isUnlocked, true);
    });

    test('cápsula futura deve permanecer bloqueada', () {
      final capsule = CapsuleModel(
        id: '2',
        title: 'Carta futura',
        message: 'Leia depois!',
        createdAt: DateTime.now(),
        unlockDate: DateTime(2099, 1, 1),
      );

      expect(capsule.isUnlocked, false);
    });

    test('modelo deve converter para JSON e retornar', () {
      final original = CapsuleModel(
        id: '3',
        title: 'Memória',
        message: 'Uma mensagem',
        createdAt: DateTime(2026, 1, 1),
        unlockDate: DateTime(2030, 1, 1),
      );

      final restored = CapsuleModel.fromJson(
        original.toJson(),
      );

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.message, original.message);
    });
  });
}

