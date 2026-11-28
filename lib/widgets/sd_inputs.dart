// ============================== widgets/sd_inputs.dart
// Girdi bileşenleri: yıldız seçici, segment sekmeleri, boş durum.
import 'package:flutter/material.dart';
import '../core/sd_theme.dart';

// 10 yıldızlı seçici (iki sıra × beş). Puan 1–10.
class StarSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const StarSelector({super.key, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150, // 5 yıldız / sıra
    child: Wrap(spacing: 2, runSpacing: 2, children: [
      for (int i = 1; i <= 10; i++)
        GestureDetector(
          onTap: () => onChanged(i),
          child: Icon(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            color: i <= value ? Sd.terra : Sd.line2, size: 26,
          ),
        ),
    ]),
  );
}

// Segment (gelecek / geçmiş). Aktif = dolu terracotta, ayraç hissi.
class SegmentTabs extends StatelessWidget {
  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentTabs({super.key, required this.tabs, required this.index, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Sd.kraft, borderRadius: BorderRadius.circular(8), border: Border.all(color: Sd.line2),
    ),
    child: Row(children: [
      for (int i = 0; i < tabs.length; i++)
        Expanded(child: GestureDetector(
          onTap: () => onChanged(i),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            alignment: Alignment.center,
            decoration: i == index
              ? BoxDecoration(
                  color: Sd.terra, borderRadius: BorderRadius.circular(6),
                  boxShadow: const [BoxShadow(color: Color(0x668A3325), offset: Offset(1, 1), blurRadius: 0)],
                )
              : null,
            child: Text(tabs[i], style: T.body.copyWith(color: i == index ? Sd.cream : Sd.ink2)),
          ),
        )),
    ]),
  );
}

// Kağıt metin alanı — kart zemin + tan kenar. Tasarım .field / .note.
// lined=true çok satırlı el yazısı not stili (Caveat), aksi halde gövde.
class SdField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final bool lined;
  const SdField({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.textAlign = TextAlign.start,
    this.lined = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = lined ? T.note : T.body.copyWith(fontSize: 16);
    final field = TextField(
      controller: controller,
      keyboardType: keyboardType ??
          (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      minLines: minLines,
      maxLines: maxLines,
      textAlign: textAlign,
      style: style,
      cursorColor: Sd.terra,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: Sd.ink3),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: Sd.card,
        border: Border.all(color: Sd.line2, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      // çok satırlı not: arkada defter çizgileri
      child: lined
          ? Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: SdRuledLinesPainter())),
                field,
              ],
            )
          : field,
    );
  }
}

// Defter çizgileri — çok satırlı not alanlarının arkasına.
class SdRuledLinesPainter extends CustomPainter {
  final double gap;
  final double firstLine;
  SdRuledLinesPainter({this.gap = 28, this.firstLine = 34});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Sd.line
      ..strokeWidth = 1.4;
    for (double y = firstLine; y < s.height; y += gap) {
      c.drawLine(Offset(10, y), Offset(s.width - 10, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Boş durum — kalp + sıcak metin.
class SdEmptyState extends StatelessWidget {
  final String title, subtitle;
  const SdEmptyState({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.favorite_border_rounded, color: Sd.ink3, size: 40),
      const SizedBox(height: 10),
      Text(title, style: T.cardTitle.copyWith(color: Sd.ink2)),
      const SizedBox(height: 4),
      Text(subtitle, style: T.hint),
    ]),
  );
}
