import 'package:zimbom/core/exports.dart';
import 'package:zimbom/widgets/sd_bottom_nav.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 1;

  // sol -> sağ: Puanlar · Günün Akışı · Listelerimiz
  final _screens = const [RateScreen(), DailyFlowScreen(), ThingsScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: SdBottomNav(
        index: _index,
        onTap: (v) => setState(() => _index = v),
      ),
    );
  }
}
