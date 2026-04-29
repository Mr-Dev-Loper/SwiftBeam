import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:system_tray/system_tray.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/app_providers.dart';
import 'ui/desktop/desktop_main.dart';
import 'ui/mobile/mobile_main.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final savedName = prefs.getString('friendly_name');
  
  runApp(
    ProviderScope(
      overrides: [
        if (savedName != null)
          friendlyNameProvider.overrideWith((ref) => savedName),
      ],
      child: const SwiftBeamApp(),
    ),
  );
}

class SwiftBeamApp extends ConsumerStatefulWidget {
  const SwiftBeamApp({super.key});

  @override
  ConsumerState<SwiftBeamApp> createState() => _SwiftBeamAppState();
}

class _SwiftBeamAppState extends ConsumerState<SwiftBeamApp> {
  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    final name = ref.read(friendlyNameProvider);
    final discovery = ref.read(discoveryServiceProvider);
    final transfer = ref.read(transferServiceProvider);
    
    final isDesktop = Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    
    // Start Discovery
    await discovery.start(
      name: name,
      port: 8080,
      isDesktop: isDesktop,
    );

    // Start Transfer Server
    final downloadDir = await getApplicationDocumentsDirectory();
    await transfer.startServer(8080, downloadDir.path);

    if (Platform.isWindows) {
      _initSystemTray();
    }
  }

  Future<void> _initSystemTray() async {
    final SystemTray systemTray = SystemTray();
    await systemTray.initTray(
      title: "SwiftBeam",
      iconPath: Platform.isWindows ? 'assets/app_icon.ico' : 'assets/app_icon.png',
    );

    final Menu menu = Menu();
    await menu.buildFrom([
      MenuItemLabel(label: 'Show', onClicked: (menuItem) => {}),
      MenuItemLabel(label: 'Exit', onClicked: (menuItem) => exit(0)),
    ]);

    await systemTray.setContextMenu(menu);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SwiftBeam',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: ThemeMode.system,
      home: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return const DesktopMain();
          } else {
            return const MobileMain();
          }
        },
      ),
    );
  }
}
