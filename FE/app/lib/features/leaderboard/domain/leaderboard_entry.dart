class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.score,
    this.isHot = false,
  });

  final String name;
  final int score;
  final bool isHot;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      name: json['name'] as String,
      score: json['score'] as int,
      isHot: json['is_hot'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'score': score, 'is_hot': isHot};
  }
}
