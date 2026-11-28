import 'package:zimbom/core/exports.dart';

class ThingsList {
  final String id;
  final String title;
  final String createdBy;
  final DateTime? createdAt;
  final int itemCount;
  final int doneCount;
  final String? photoUrl;

  ThingsList({
    required this.id,
    required this.title,
    required this.createdBy,
    this.createdAt,
    this.itemCount = 0,
    this.doneCount = 0,
    this.photoUrl,
  });

  factory ThingsList.fromFirestore(String id, Map<String, dynamic> data) {
    return ThingsList(
      id: id,
      title: data['title'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      doneCount: (data['doneCount'] as num?)?.toInt() ?? 0,
      photoUrl: data['photoUrl'],
    );
  }
}

class ThingItem {
  final String id;
  final String content;
  final String addedBy;
  final DateTime? createdAt;
  final bool isDone;

  ThingItem({
    required this.id,
    required this.content,
    required this.addedBy,
    this.createdAt,
    this.isDone = false,
  });

  factory ThingItem.fromFirestore(String id, Map<String, dynamic> data) {
    return ThingItem(
      id: id,
      content: data['content'] ?? '',
      addedBy: data['addedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isDone: data['isDone'] ?? false,
    );
  }
}