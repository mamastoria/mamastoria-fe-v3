class Comic {
  final int id;
  final String? title;
  final String? summary;
  final String status;

  Comic({required this.id, this.title, this.summary, required this.status});

  factory Comic.fromJson(Map<String, dynamic> json) {
    return Comic(
      // Backend sometimes sends 'id', sometimes 'comic_id'
      id: (json['id'] ?? json['comic_id']) as int,
      title: json['title'] as String?,
      summary: json['summary'] as String?,
      // Default to IDLE if not provided
      status: (json['status'] ?? json['draft_job_status'] ?? 'IDLE') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'summary': summary, 'status': status};
  }

  // CopyWith method for immutability updates if needed
  Comic copyWith({int? id, String? title, String? summary, String? status}) {
    return Comic(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      status: status ?? this.status,
    );
  }
}
