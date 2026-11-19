import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'services/activity_service.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/category_classifier.dart';
import 'services/local_category_classifier.dart';
import 'services/user_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check est exigé par Firebase AI Logic (classification des images).
  // En debug (émulateur), le fournisseur « debug » affiche dans les logs un
  // jeton à enregistrer dans la console Firebase ; en release, Play Integrity.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  }
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => ActivityService()),
        Provider(create: (_) => CartService()),
        Provider(create: (_) => UserService()),
        Provider<CategoryClassifier>(create: (_) => _createClassifier()),
      ],
      child: const MiagedApp(),
    ),
  );
}

/// Sur mobile : modèle local ML Kit, avec Gemini en secours.
/// Ailleurs (web) : Gemini seul, ML Kit n'existant que sur Android et iOS.
CategoryClassifier _createClassifier() {
  final remote = GeminiCategoryClassifier();
  final isMobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!isMobile) return remote;
  return HybridCategoryClassifier(
    local: LocalCategoryClassifier(),
    remote: remote,
  );
}

class MiagedApp extends StatelessWidget {
  const MiagedApp({super.key});

  static const title = 'MIAGED';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const LoginPage(),
    );
  }
}
