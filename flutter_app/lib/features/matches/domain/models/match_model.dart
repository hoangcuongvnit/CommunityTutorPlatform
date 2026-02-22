/// Domain model for a row in the `matches` table.
class MatchModel {
  final String id;
  final String requestId;
  final String tutorId;
  final String status; // 'pending' | 'accepted' | 'rejected' | 'connected'
  final String? aiReason;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const MatchModel({
    required this.id,
    required this.requestId,
    required this.tutorId,
    required this.status,
    this.aiReason,
    required this.createdAt,
    this.updatedAt,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) => MatchModel(
        id: json['id'] as String,
        requestId: json['request_id'] as String,
        tutorId: json['tutor_id'] as String,
        status: json['status'] as String,
        aiReason: json['ai_reason'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : null,
      );

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isConnected => status == 'connected';
}
