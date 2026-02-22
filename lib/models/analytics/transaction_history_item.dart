class TransactionHistoryItem {
  TransactionHistoryItem({
    required this.id,
    required this.type,
    required this.amount,
    this.description,
    this.createdAt,
    this.comicId,
    this.comicCode,
    this.comicTitle,
  });

  final int id;
  final String type;
  final double amount;
  final String? description;
  final DateTime? createdAt;
  final int? comicId;
  final String? comicCode;
  final String? comicTitle;

  factory TransactionHistoryItem.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryItem(
      id: json['id'] as int,
      type: (json['type'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      comicId: json['comic_id'] as int?,
      comicCode: json['comic_code'] as String?,
      comicTitle: json['comic_title'] as String?,
    );
  }
}
