// ============================== widgets/paper_background.dart
// Kağıt zemin: krem + ince nokta dokusu. Asset gerekmez (CustomPaint).
import 'package:flutter/material.dart';
import '../core/sd_theme.dart';
import 'paper_bits.dart';

class PaperBackground extends StatelessWidget {
  final Widget child;
  const PaperBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Dots(), child: child);
}

class _Dots extends CustomPainter {
  static const gap = 15.0;
  static const radius = 1.1;
  @override
  void paint(Canvas c, Size s) {
    c.drawColor(Sd.paper, BlendMode.src);
    // noktalı defter dokusu — kağıt üstünde görünür ama yazıyı bastırmayan ton
    final dot = Paint()..color = const Color(0x24785A32);
    for (double y = 0; y < s.height; y += gap) {
      for (double x = 0; x < s.width; x += gap) {
        c.drawCircle(Offset(x, y), radius, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Hazır iskele: kağıt zemin + şeffaf başlık (Caveat) + sağda opsiyonel aksiyon.
class PaperScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? action; // başlık satırının sağı (ekle / tarih vb.)
  final Widget? leading; // başlığın solu (bölüm ikonu)
  const PaperScaffold({
    super.key,
    required this.title,
    required this.body,
    this.action,
    this.leading,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Sd.paper,
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 9),
                    ],
                    Expanded(child: Text(title, style: T.screenTitle)),
                    ?action,
                  ],
                ),
              ),
              // defter sayfası "yırtık kenar" — app bar'ı içerikten ayırır
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SdDashedDivider(
                  color: Sd.line2,
                  dash: 5,
                  gap: 4,
                  thickness: 1.4,
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
