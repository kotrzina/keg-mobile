class ChatMessage {
  final String text;
  final String from;

  const ChatMessage({
    required this.text,
    required this.from,
  });

  bool get isFromUser => from == 'me';

  Map<String, dynamic> toJson() => {
        'text': text,
        'from': from,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'] as String,
        from: json['from'] as String,
      );

  factory ChatMessage.user(String text) => ChatMessage(text: text, from: 'me');

  factory ChatMessage.bot(String text) => ChatMessage(text: text, from: 'bot');
}
