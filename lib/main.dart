import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'ai_config.dart';
import 'app.dart';
import 'core/services/ai_service.dart';
import 'core/services/firebase_service.dart';
import 'core/services/local_cache_service.dart';
import 'core/services/notification_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/study_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/study_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final cacheService = LocalCacheService();
  await cacheService.initialize();

  final firebaseService = AppFirebaseService();
  await firebaseService.initialize();

  final notificationService = NotificationService();
  await notificationService.initialize();

  final aiService = AiService(openAiApiKey: AiConfig.getOpenAiApiKey());
  final authRepository = AuthRepository(
    firebaseService: firebaseService,
    cacheService: cacheService,
  );
  final studyRepository = StudyRepository(
    cacheService: cacheService,
    firebaseService: firebaseService,
    aiService: aiService,
  );

  final authViewModel = AuthViewModel(authRepository);
  authViewModel.listenAuthState();

  final studyViewModel = StudyViewModel(studyRepository);
  await studyViewModel.load();

  final themeViewModel = ThemeViewModel(cacheService)..load();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: notificationService),
        ChangeNotifierProvider.value(value: authViewModel),
        ChangeNotifierProvider.value(value: studyViewModel),
        ChangeNotifierProvider.value(value: themeViewModel),
      ],
      child: const AIStudyHubApp(),
    ),
  );
}
