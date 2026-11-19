import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'services/activity_service.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/category_classifier.dart';
import 'services/mlkit_category_classifier.dart';
import 'services/user_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => ActivityService()),
        Provider(create: (_) => CartService()),
        Provider(create: (_) => UserService()),
        Provider<CategoryClassifier>(
          create: (_) => MlKitCategoryClassifier(),
          dispose: (_, classifier) =>
              (classifier as MlKitCategoryClassifier).close(),
        ),
      ],
      child: const MiagedApp(),
    ),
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
