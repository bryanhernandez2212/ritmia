import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime timestamp;
  /// reactions: { '👍': ['uid1', 'uid2'], '❤️': ['uid3'] }
  final Map<String, List<String>> reactions;
  /// If this is a reply, the id of the parent comment
  final String? replyToId;
  /// If this is a reply, the display name of the person being replied to
  final String? replyToName;

  Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.timestamp,
    this.reactions = const {},
    this.replyToId,
    this.replyToName,
  });

  bool get isReply => replyToId != null && replyToId!.isNotEmpty;

  factory Comment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawReactions = data['reactions'] as Map<String, dynamic>? ?? {};
    final reactions = rawReactions.map(
      (emoji, uids) => MapEntry(emoji, List<String>.from(uids as List)),
    );
    return Comment(
      id: doc.id,
      postId: data['postId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Usuario',
      content: data['content'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reactions: reactions,
      replyToId: data['replyToId'] as String?,
      replyToName: data['replyToName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'timestamp': FieldValue.serverTimestamp(),
      'reactions': {},
      if (replyToId != null) 'replyToId': replyToId,
      if (replyToName != null) 'replyToName': replyToName,
    };
  }
}
