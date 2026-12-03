import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/capsule_model.dart';
import '../repositories/capsule_repository.dart';
import '../services/quote_service.dart';

enum CapsuleStatus { loading, success, empty, error }

class CapsuleViewModel extends ChangeNotifier {
  final CapsuleRepository repository;
  final QuoteService quoteService;

  CapsuleViewModel({required this.repository, required this.quoteService});

  List<CapsuleModel> capsules = [];

  CapsuleStatus status = CapsuleStatus.loading;

  String dailyQuote = 'O futuro começa com as escolhas de hoje.';

  String? errorMessage;

  Future<void> initialize() async {
    await loadCapsules();
    await loadQuote();
  }

  Future<void> loadCapsules() async {
    status = CapsuleStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      capsules = await repository.getCapsules();

      status = capsules.isEmpty ? CapsuleStatus.empty : CapsuleStatus.success;
    } catch (e) {
      errorMessage = 'Não foi possível carregar suas cápsulas.';
      status = CapsuleStatus.error;
    }

    notifyListeners();
  }

  Future<void> loadQuote() async {
    dailyQuote = await quoteService.getDailyQuote();
    notifyListeners();
  }

  Future<void> addCapsule({
    required String title,
    required String message,
    required DateTime unlockDate,
    String? imagePath,
  }) async {
    final capsule = CapsuleModel(
      id: const Uuid().v4(),
      title: title,
      message: message,
      createdAt: DateTime.now(),
      unlockDate: unlockDate,
      imagePath: imagePath,
    );

    await repository.addCapsule(capsule);

    await loadCapsules();
  }

  Future<void> updateCapsule(CapsuleModel capsule) async {
    await repository.updateCapsule(capsule);
    await loadCapsules();
  }

  Future<void> deleteCapsule(String id) async {
    await repository.deleteCapsule(id);
    await loadCapsules();
  }
}
