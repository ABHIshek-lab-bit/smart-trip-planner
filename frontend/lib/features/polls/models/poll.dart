class Poll {
  final int id;
  final int tripId;
  final String question;
  final List<PollOption> options;
  final int createdBy;
  final DateTime createdAt;

  Poll({
    required this.id,
    required this.tripId,
    required this.question,
    required this.options,
    required this.createdBy,
    required this.createdAt,
  });

  factory Poll.fromJson(Map<String, dynamic> json) {
    return Poll(
      id: json['id'],
      tripId: json['trip'] ?? 0,
      question: json['question'],
      options: (json['options'] as List?)
              ?.map((o) => PollOption.fromJson(o))
              .toList() ??
          [],
      createdBy: json['created_by'] is int
          ? json['created_by']
          : (json['created_by'] != null ? json['created_by']['id'] ?? 0 : 0),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip': tripId,
      'question': question,
      'options': options.map((o) => o.toJson()).toList(),
    };
  }
}

class PollOption {
  final int? id;
  final String text;
  final int voteCount;
  final bool votedByMe;

  PollOption({
    this.id,
    required this.text,
    this.voteCount = 0,
    this.votedByMe = false,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id'],
      text: json['text'],
      voteCount: json['vote_count'] ?? 0,
      votedByMe: json['voted_by_user'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'vote_count': voteCount,
      'voted_by_user': votedByMe,
    };
  }
}
