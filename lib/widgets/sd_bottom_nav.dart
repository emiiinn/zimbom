// ============================== widgets/sd_bottom_nav.dart
// SEÇİLEN NAVBAR. Aktif sekmenin ikonu içi boş (outline) hâlden içi DOLU
// terracotta'ya döner; yazısı da terracotta olur. Üstte/altta çizgi, nokta,
// ek gösterge YOK. Kraft zemin + kesikli üst kenar.
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../core/sd_theme.dart';

class SdBottomNav extends StatelessWidget {
  final int index; // 0 Puanlar · 1 Günün Akışı · 2 Listelerimiz
  final ValueChanged<int> onTap;
  const SdBottomNav({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Sd.kraft,
        border: Border(top: BorderSide(color: Sd.line2)),
      ),
      padding: EdgeInsets.only(
        top: 8,
        bottom: 8 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Material ikonlar: pasif=outline, aktif=dolu (içi boş -> içi dolu).
          _item(
            0,
            'Puanlar',
            (active, color) => Icon(
              active ? Icons.star_rounded : Icons.star_border_rounded,
              color: color,
              size: 24,
            ),
          ),
          _item(
            1,
            'Günün Akışı',
            (active, color) => Icon(
              active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: color,
              size: 24,
            ),
          ),
          // HugeIcon: stroke ikon (dolu varyantı yok) -> aktif/pasif renkle.
          _item(
            2,
            'Listelerimiz',
            (active, color) => HugeIcon(
              icon: HugeIcons.strokeRoundedTaskDaily01,
              color: color,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    int i,
    String label,
    Widget Function(bool active, Color color) icon,
  ) {
    final active = i == index;
    final color = active
        ? Sd.terra
        : Sd.ink3; // aktif: terracotta · pasif: soluk
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(i),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon(active, color),
          const SizedBox(height: 3),
          Text(label, style: T.hint.copyWith(color: color)),
        ],
      ),
    );
  }
}
