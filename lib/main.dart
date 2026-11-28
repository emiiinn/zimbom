import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/sd_splash.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Native splash'ı (krem + kalp) ekranda tut: Firebase kurulurken ve
  // Flutter ilk frame'ini çizene kadar beyaz parlama olmasın.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Sevgi Defteri global teması: Material'ın kendi bileşenleri de
    // (tarih seçici, metin seçim tutamaçları, spinner) terracotta/kağıt gelsin.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: Sd.terra,
          brightness: Brightness.light,
        ).copyWith(
          primary: Sd.terra,
          onPrimary: Sd.cream,
          surface: Sd.card,
          onSurface: Sd.ink,
        );
    return MaterialApp(
      title: 'zimbom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: Sd.paper,
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Sd.terra,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Sd.terra,
          selectionHandleColor: Sd.terra,
          selectionColor: Color(0x33C2533F), // terracotta ~%20
        ),
        datePickerTheme: const DatePickerThemeData(backgroundColor: Sd.card),
      ),
      home: const SplashGate(),
    );
  }
}

// Açılışta SdSplash gösterir, 5 sn sonra RootScreen'e yumuşak bir geçişle döner.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    // SdSplash (krem + kalp) ilk frame'i çizilir çizilmez native splash'ı
    // kaldır: iki ekran da aynı göründüğü için geçiş görünmez olur.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
    Future.delayed(const Duration(milliseconds: 5000), () {
      // burası splash screen süresi
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) => const RootScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SdSplash();
}
