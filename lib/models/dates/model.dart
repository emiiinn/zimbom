import 'package:zimbom/core/exports.dart';

class Dates {
  final String id;
  final String title;
  final DateTime? date;
  final DateTime? createdAt;
  final String? createdBy;

  Dates({
    required this.id,
    required this.title,
    this.createdBy,
    this.createdAt,
    this.date,
  });

  factory Dates.fromFirestore(String id, Map<String, dynamic> data) {
    return Dates(
      id: id,
      title: data["title"] ?? '',
      date: (data['date'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      createdBy: data["createdBy"] ?? "",
    );
  }
}
