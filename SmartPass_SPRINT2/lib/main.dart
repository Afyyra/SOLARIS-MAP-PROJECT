import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'theme/app_palette.dart';
import 'views/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }

  final themeVm = ThemeViewModel();
  await themeVm.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider.value(value: themeVm),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart-Pass',
      theme: ThemeData(primarySwatch: Colors.red),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF960000),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: context.watch<ThemeViewModel>().isDark
          ? ThemeMode.dark
          : ThemeMode.light,
      builder: (context, child) {
        AppPalette.dark = context.read<ThemeViewModel>().isDark;
        return child!;
      },
      home: const AuthWrapper(), // AuthWrapper handles all routing securely
    );
  }
}
