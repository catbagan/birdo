import 'package:device_preview/device_preview.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'theme/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    DevicePreview(enabled: true, builder: (context) => const BirdoTasks()),
  );
}

class BirdoTasks extends StatelessWidget {
  const BirdoTasks({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final appState = AppState();
        appState.loadTasks();
        return appState;
      },
      child: MaterialApp(
        title: 'Birdo Tasks',
        debugShowCheckedModeBanner: false,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
          },
        ),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: BirdoColors.surfaceGreen,
            surface: BirdoColors.surfaceBackground,
          ),
          scaffoldBackgroundColor: BirdoColors.surfaceBackground,
          textTheme: GoogleFonts.rubikTextTheme(ThemeData.light().textTheme),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
