class Message {
  final String from;
  final String text;
  final DateTime timestamp;

  Message({
    required this.from,
    required this.text,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      from: json['from'] ?? '',
      text: json['text'] ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'from': from,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
