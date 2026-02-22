/// Domain model for a row in the `tutor_metadata` table.
class TutorMetadataModel {
  final String id;
  final List<String> subjects;
  final List<String> grades;
  final Map<String, dynamic>? locationJson;
  final String? bio;
  final List<dynamic>? scheduleJson;
  final bool isVerified;
  final double? rating;
  final String? fcmToken;
  final String? certificateUrl;

  const TutorMetadataModel({
    required this.id,
    required this.subjects,
    required this.grades,
    this.locationJson,
    this.bio,
    this.scheduleJson,
    required this.isVerified,
    this.rating,
    this.fcmToken,
    this.certificateUrl,
  });

  factory TutorMetadataModel.fromJson(Map<String, dynamic> json) {
    return TutorMetadataModel(
      id: json['id'] as String,
      subjects: List<String>.from(json['subjects'] as List? ?? []),
      grades: List<String>.from(json['grades'] as List? ?? []),
      locationJson: json['location_json'] as Map<String, dynamic>?,
      bio: json['bio'] as String?,
      scheduleJson: json['schedule_json'] as List<dynamic>?,
      isVerified: json['is_verified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble(),
      fcmToken: json['fcm_token'] as String?,
      certificateUrl: json['certificate_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjects': subjects,
        'grades': grades,
        'location_json': locationJson,
        'bio': bio,
        'schedule_json': scheduleJson,
        'is_verified': isVerified,
        'rating': rating,
        'fcm_token': fcmToken,
        'certificate_url': certificateUrl,
      };

  TutorMetadataModel copyWith({
    List<String>? subjects,
    List<String>? grades,
    Map<String, dynamic>? locationJson,
    String? bio,
    List<dynamic>? scheduleJson,
    bool? isVerified,
    double? rating,
    String? fcmToken,
    String? certificateUrl,
  }) {
    return TutorMetadataModel(
      id: id,
      subjects: subjects ?? this.subjects,
      grades: grades ?? this.grades,
      locationJson: locationJson ?? this.locationJson,
      bio: bio ?? this.bio,
      scheduleJson: scheduleJson ?? this.scheduleJson,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      fcmToken: fcmToken ?? this.fcmToken,
      certificateUrl: certificateUrl ?? this.certificateUrl,
    );
  }
}
