import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'repositories/capsule_repository.dart';
import 'services/quote_service.dart';
import 'viewmodels/capsule_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (_) => CapsuleViewModel(
        repository: CapsuleRepository(),
        quoteService: QuoteService(),
      ),
      child: const ChronosApp(),
    ),
  );
}
