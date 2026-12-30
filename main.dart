import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  final appState = AppState(storage);
  runApp(VeeraFitApp(state: appState));
  await appState.init();
}

class VeeraFitApp extends StatelessWidget {
  final AppState state;
  const VeeraFitApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Veera Fit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF05080F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF0D1320),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: AnimatedBuilder(
        animation: state,
        builder: (_, __) {
          if (state.isLoading) {
            return const Scaffold(
              backgroundColor: Color(0xFF05080F),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF00E676)),
              ),
            );
          }
          return HomeShell(state: state);
        },
      ),
    );
  }
}
