class TriageResult {
  final String priority;
  final int score;
  final String reason;
  final String prioritySource;
  final List<String> flags;

  TriageResult({
    required this.priority,
    required this.score,
    required this.reason,
    this.prioritySource = 'vitals',
    this.flags = const [],
  });

  factory TriageResult.fromJson(Map<String, dynamic> json) {
    return TriageResult(
      priority: (json['priority'] ?? 'P4').toString(),
      score: json['score'] is int
          ? json['score']
          : int.tryParse(json['score']?.toString() ?? '') ?? 0,
      reason: (json['reason'] ?? '').toString(),
      prioritySource: (json['prioritySource'] ?? 'vitals').toString(),
      flags: (json['flags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}