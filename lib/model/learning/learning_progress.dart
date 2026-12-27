class LearningProgress {
  final String pointId;
  final DateTime completedAt;

  const LearningProgress({required this.pointId, required this.completedAt});

  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    return LearningProgress(
      pointId: json['pointId'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'pointId': pointId,
    'completedAt': completedAt.toIso8601String(),
  };
}
