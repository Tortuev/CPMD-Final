import 'package:ai_studyhub/app.dart';
import 'package:ai_studyhub/core/services/ai_service.dart';
import 'package:ai_studyhub/core/services/firebase_service.dart';
import 'package:ai_studyhub/core/services/local_cache_service.dart';
import 'package:ai_studyhub/core/services/notification_service.dart';
import 'package:ai_studyhub/repositories/auth_repository.dart';
import 'package:ai_studyhub/repositories/study_repository.dart';
import 'package:ai_studyhub/viewmodels/auth_viewmodel.dart';
import 'package:ai_studyhub/viewmodels/study_viewmodel.dart';
import 'package:ai_studyhub/viewmodels/theme_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app opens onboarding or dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final cache = LocalCacheService();
    await cache.initialize();
    final firebase = AppFirebaseService();
    final ai = AiService();
    final auth = AuthViewModel(
      AuthRepository(firebaseService: firebase, cacheService: cache),
    );
    final study = StudyViewModel(
      StudyRepository(
        cacheService: cache,
        firebaseService: firebase,
        aiService: ai,
      ),
    );
    final theme = ThemeViewModel(cache)..load();
    await study.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: NotificationService()),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: study),
          ChangeNotifierProvider.value(value: theme),
        ],
        child: const AIStudyHubApp(),
      ),
    );

    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.textContaining('AI StudyHub'), findsWidgets);
  });
}
