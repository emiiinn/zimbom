// ============================== widgets/sd_splash.dart
// AÇILIŞ EKRANI. Açık kağıt kapak + kesikli dikiş çerçevesi + daire (mühür)
// içinde outline kalp + altında özel söz. Uygulama adı / logo YOK.
import 'package:flutter/material.dart';
import '../core/sd_theme.dart';
import 'paper_background.dart';

class SdSplash extends StatelessWidget {
  const SdSplash({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Sd.paper,
      body: PaperBackground(
        child: Stack(children: [
          // kesikli dikiş çerçevesi
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: CustomPaint(painter: _StitchFrame()),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // daire mühür: soluk dış halka + ana halka + içi boş kalp
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Sd.terra.withValues(alpha: .22)),
                      ),
                    ),
                    Container(
                      width: 104,
                      height: 104,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          Sd.card.withValues(alpha: .55),
                          Sd.card.withValues(alpha: 0),
                        ]),
                        border: Border.all(color: Sd.terra, width: 1.6),
                      ),
                      child: const Icon(Icons.favorite_border_rounded,
                          color: Sd.terra, size: 50),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('sen hep benimlesin',
                    textAlign: TextAlign.center,
                    style: T.screenTitle.copyWith(fontSize: 34)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// Kesikli (dikiş) yuvarlak çerçeve — soluk terracotta, kısa çizgiler.
class _StitchFrame extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = Sd.terra.withValues(alpha: .42);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(18)));
    const dash = 6.0, gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = (dist + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
