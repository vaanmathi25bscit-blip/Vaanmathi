import 'package:flutter/material.dart';
import 'providers/hourvia_controller.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HourviaApp());
}

class HourviaApp extends StatefulWidget {
  const HourviaApp({super.key});

  @override
  State<HourviaApp> createState() => _HourviaAppState();
}

class _HourviaAppState extends State<HourviaApp> {
  final HourviaController _controller = HourviaController();
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Hourvia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.darkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: _isSignedIn
              ? HomeShell(controller: _controller)
              : LoginScreen(
                  onLoginSuccess: (_) => setState(() => _isSignedIn = true),
                ),
        );
      },
    );
  }
}
