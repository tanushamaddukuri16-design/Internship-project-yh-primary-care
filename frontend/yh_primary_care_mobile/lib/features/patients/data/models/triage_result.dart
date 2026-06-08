class TriageResult {
  final String priority;
  final int score;
  final String reason;

  TriageResult({
    required this.priority,
    required this.score,
    required this.reason,
  });

  factory TriageResult.fromJson(Map<String, dynamic> json) {
    return TriageResult(
      priority: (json['priority'] ?? 'P4').toString(),
      score: json['score'] is int
          ? json['score']
          : int.tryParse(json['score']?.toString() ?? '') ?? 0,
      reason: (json['reason'] ?? '').toString(),
    );
  }
}
