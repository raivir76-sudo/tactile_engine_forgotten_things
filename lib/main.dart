import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';
import 'package:tactile_engine_forgotten_things/services/haptics_service.dart';
import 'package:tactile_engine_forgotten_things/services/notification_service.dart';
import 'package:tactile_engine_forgotten_things/services/storage_service.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/app_shell_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider<AppProvider>(
      create: (_) => AppProvider(
        storageService: StorageService(),
        notificationService: NotificationService(),
        hapticsService: HapticsService(),
      ),
      child: const TactileEngineApp(),
    ),
  );
}

class TactileEngineApp extends StatelessWidget {
  const TactileEngineApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData lightTheme = ThemeData(
      colorSchemeSeed: const Color(0xFF005B4D),
      brightness: Brightness.light,
      useMaterial3: true,
    );

    final ThemeData darkTheme = ThemeData(
      colorSchemeSeed: const Color(0xFF6BE3CB),
      brightness: Brightness.dark,
      useMaterial3: true,
    );

    return Consumer<AppProvider>(
      builder: (BuildContext context, AppProvider provider, _) {
        return MaterialApp(
          title: 'Tactile Engine: Forgotten Things',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: provider.settings.themeMode,
          home: const _BootstrapScreen(),
        );
      },
    );
  }
}

class _BootstrapScreen extends StatefulWidget {
  const _BootstrapScreen();

  @override
  State<_BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends State<_BootstrapScreen> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = context.read<AppProvider>().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Initialization failed: ${snapshot.error}'),
              ),
            ),
          );
        }

        return const AppShellScreen();
      },
    );
  }
}
