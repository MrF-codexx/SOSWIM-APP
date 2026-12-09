import 'package:cloud_firestore/cloud_firestore.dart';

class UserLog {
  final String logId;
  final String authorId;
  final String authorRole;
  final String authorName;
  final String category;
  final String note;
  final DateTime createdAtUtc;

  const UserLog({
    required this.logId,
    required this.authorId,
    required this.authorRole,
    required this.authorName,
    required this.category,
    required this.note,
    required this.createdAtUtc,
  });

  Map<String, Object?> toDocument() {
    return {
      'LogId': logId,
      'AuthorId': authorId,
      'AuthorRole': authorRole,
      'AuthorName': authorName,
      'Category': category,
      'Note': note,
      'CreatedAtUtc': Timestamp.fromDate(createdAtUtc),
    };
  }

  static UserLog fromDocument(String docId, Map<String, dynamic> data) {
    final rawDate = data['CreatedAtUtc'];
    DateTime createdAt;
    if (rawDate is Timestamp) {
      createdAt = rawDate.toDate().toUtc();
    } else if (rawDate is String) {
      createdAt = DateTime.tryParse(rawDate)?.toUtc() ?? DateTime.now().toUtc();
    } else {
      createdAt = DateTime.now().toUtc();
    }

    return UserLog(
      logId: (data['LogId'] as String?)?.isNotEmpty == true
          ? data['LogId'] as String
          : docId,
      authorId: (data['AuthorId'] ?? '') as String,
      authorRole: (data['AuthorRole'] ?? 'swimmer') as String,
      authorName: (data['AuthorName'] ?? '') as String,
      category: (data['Category'] ?? 'Other') as String,
      note: (data['Note'] ?? '') as String,
      createdAtUtc: createdAt,
    );
  }
}
