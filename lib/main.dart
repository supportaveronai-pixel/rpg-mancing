import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/loading_screen.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Game mobile: kunci orientasi potret
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final state = GameState();
  await state.load();
  runApp(RpgMancingApp(state: state));
}

const kBg = Color(0xFF071B2E);
const kPanel = Color(0xFF0E2A44);
const kAccent = Color(0xFF35D0BA);
const kGold = Color(0xFFFFC857);

class RpgMancingApp extends StatelessWidget {
  final GameState state;
  const RpgMancingApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'RPG Mancing',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: kBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: kAccent,
              brightness: Brightness.dark,
              surface: kPanel,
            ),
            cardTheme: CardThemeData(
              color: kPanel,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFF1D4566)),
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: kBg,
              elevation: 0,
              centerTitle: false,
            ),
            snackBarTheme: const SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
            ),
          ),
          home: LoadingScreen(state: state),
          builder: (context, child) => Container(
            color: const Color(0xFF04121E),
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
