// ============================== widgets/paper_bits.dart
// Kağıt parçaları: kart, washi bant, polaroid, tarih damgası ve butonlar.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/sd_theme.dart';

// Hafif eğik kağıt kart. tilt = derece (±0.6–1.8 önerilir).
class PaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double tilt;
  const PaperCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.tilt = -0.8});
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt * math.pi / 180,
    child: Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Sd.card,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Sd.edge),
        boxShadow: const [BoxShadow(color: Color(0x2E4A3F35), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: child,
    ),
  );
}

// Kesikli yatay ayraç — defter çizgisi hissi (kitap/hatıra listeleri).
class SdDashedDivider extends StatelessWidget {
  final Color color;
  final double dash, gap, thickness;
  const SdDashedDivider({
    super.key,
    this.color = Sd.line,
    this.dash = 4,
    this.gap = 4,
    this.thickness = 1,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: thickness,
    width: double.infinity,
    child: CustomPaint(painter: _DashPainter(color, dash, gap, thickness)),
  );
}

class _DashPainter extends CustomPainter {
  final Color color;
  final double dash, gap, thickness;
  _DashPainter(this.color, this.dash, this.gap, this.thickness);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = thickness;
    double x = 0;
    while (x < s.width) {
      c.drawLine(Offset(x, s.height / 2), Offset((x + dash).clamp(0, s.width), s.height / 2), p);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Washi bant — kartın köşesine Positioned ile koy, hafif dönük.
class WashiTape extends StatelessWidget {
  final double width, height, tilt;
  const WashiTape({super.key, this.width = 56, this.height = 16, this.tilt = -4});
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt * math.pi / 180,
    child: Container(
      width: width, height: height,
      decoration: BoxDecoration(color: Sd.tape, border: Border.all(color: const Color(0x61966E28))),
    ),
  );
}

// Polaroid — beyaz çerçeve, kare foto, altına Caveat başlık, hafif eğik.
class Polaroid extends StatelessWidget {
  final Widget photo;
  final String caption;
  final double tilt;
  const Polaroid({super.key, required this.photo, required this.caption, this.tilt = -1.2});
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt * math.pi / 180,
    child: Container(
      padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Sd.edge),
        // polaroid'i kağıt zeminden ("stant") kaldıran yumuşak gölge
        boxShadow: const [
          BoxShadow(color: Color(0x734A3F35), blurRadius: 12, spreadRadius: -5, offset: Offset(0, 5)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AspectRatio(aspectRatio: 1, child: photo),
        Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Text(caption, style: T.note)),
      ]),
    ),
  );
}

// Tarih damgası — daire içinde gün + ay (Special Elite).
class DateStamp extends StatelessWidget {
  final String day, month;
  const DateStamp({super.key, required this.day, required this.month});
  @override
  Widget build(BuildContext context) => Container(
    width: 46, height: 46, alignment: Alignment.center,
    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Sd.terra, width: 1.5)),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(day,   style: T.stampNum.copyWith(fontSize: 15, height: 1)),
      Text(month, style: T.label.copyWith(color: Sd.terra, fontSize: 8)),
    ]),
  );
}

// Birincil buton — terracotta + koyu kenar + sert 'ofset' gölge.
class SdPrimaryButton extends StatelessWidget {
  final String text; final VoidCallback? onTap;
  const SdPrimaryButton(this.text, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(7),
      boxShadow: const [BoxShadow(color: Color(0x598A3325), offset: Offset(2, 2), blurRadius: 0)],
    ),
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Sd.terra, foregroundColor: Sd.cream,
        side: const BorderSide(color: Sd.terraDeep, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        elevation: 0, textStyle: T.body,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      ),
      child: Text(text),
    ),
  );
}

// İkincil / vazgeç — çerçeveli, kağıt üstü.
class SdGhostButton extends StatelessWidget {
  final String text; final VoidCallback? onTap;
  const SdGhostButton(this.text, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      backgroundColor: Sd.card, foregroundColor: Sd.ink,
      side: const BorderSide(color: Sd.line2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      textStyle: T.body, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    ),
    child: Text(text),
  );
}
