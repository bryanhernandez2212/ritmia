import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../theme/app_colors.dart';
import '../../models/post_model.dart';
import '../../models/comment_model.dart';
import '../../services/firebase_service.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;

  const PostDetailScreen({
    super.key,
    required this.post,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isPostingComment = false;
  String? _currentUserId;
  Comment? _replyingTo; // comment being replied to
  final FocusNode _inputFocusNode = FocusNode();

  static const List<String> _reactionEmojis = ['👍', '❤️', '😂', '🎸', '🔥'];

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  @override
  void dispose() {
    _inputFocusNode.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _firebaseService.getCurrentUser();
    if (mounted) setState(() => _currentUserId = user?.uid);
  }

  void _setReplyingTo(Comment comment) {
    setState(() => _replyingTo = comment);
    _inputFocusNode.requestFocus();
    HapticFeedback.selectionClick();
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  void _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isPostingComment = true);
    final reply = _replyingTo;

    try {
      await _firebaseService.addComment(
        widget.post.id,
        content,
        replyToId: reply?.id,
        replyToName: reply?.authorName,
      );
      _commentController.clear();
      setState(() => _replyingTo = null);
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al enviar el comentario'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPostingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Publicación',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildPostContent(),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Text(
                      'Comentarios',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                _buildCommentsStream(),
              ],
            ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildPostContent() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.electricBlue.withValues(alpha: 0.2),
                child: Text(
                  widget.post.authorName.isNotEmpty ? widget.post.authorName[0].toUpperCase() : 'M',
                  style: const TextStyle(color: AppColors.electricBlue),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.post.authorName,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'hace ${timeago.format(widget.post.timestamp, locale: 'es')}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.post.content,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getCommentsStream(widget.post.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Center(child: Text('Error: ${snapshot.error}', style: GoogleFonts.inter(color: Colors.white))),
          );
        }

        if (!snapshot.hasData) {
          return const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator(color: AppColors.vibrantPurple)),
          );
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'Sé el primero en comentar',
                  style: GoogleFonts.inter(color: AppColors.textSecondary),
                ),
              ),
            ),
          );
        }

        // Parse all comments
        final allComments = docs.map((d) => Comment.fromFirestore(d)).toList();

        // Separate root comments and replies
        final roots = allComments.where((c) => !c.isReply).toList();
        final repliesMap = <String, List<Comment>>{};
        for (final c in allComments.where((c) => c.isReply)) {
          repliesMap.putIfAbsent(c.replyToId!, () => []).add(c);
        }

        // Build ordered flat list: root → its replies → next root → ...
        final ordered = <({Comment comment, bool isReply})>[];
        for (final root in roots) {
          ordered.add((comment: root, isReply: false));
          final replies = repliesMap[root.id] ?? [];
          for (final reply in replies) {
            ordered.add((comment: reply, isReply: true));
          }
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = ordered[index];
              return _buildCommentTile(item.comment, isReplyDisplay: item.isReply);
            },
            childCount: ordered.length,
          ),
        );
      },
    );
  }

  Widget _buildCommentTile(Comment comment, {bool isReplyDisplay = false}) {
    return Padding(
      padding: EdgeInsets.only(
        left: isReplyDisplay ? 56 : 24, // indent replies
        right: 24,
        top: isReplyDisplay ? 4 : 8,
        bottom: isReplyDisplay ? 4 : 8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceDark,
            child: Text(
              comment.authorName.isNotEmpty ? comment.authorName[0].toUpperCase() : 'U',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () => _showReactionPicker(comment),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              comment.authorName,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              timeago.format(comment.timestamp, locale: 'es'),
                              style: GoogleFonts.inter(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        // Reply target label
                        if (comment.isReply) ...[  
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.reply, size: 12, color: AppColors.cyanBright),
                              const SizedBox(width: 4),
                              Text(
                                '@${comment.replyToName}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.cyanBright,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          comment.content,
                          style: GoogleFonts.inter(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        // Reactions row
                        if (comment.reactions.isNotEmpty) ..._buildReactionBadges(comment),
                      ],
                    ),
                  ),
                ),
                // Responder button
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: GestureDetector(
                    onTap: () => _setReplyingTo(comment),
                    child: Text(
                      'Responder',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReactionBadges(Comment comment) {
    final uid = _currentUserId;
    return [
      const SizedBox(height: 10),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: comment.reactions.entries
            .where((e) => e.value.isNotEmpty)
            .map((entry) {
          final emoji = entry.key;
          final uids = entry.value;
          final isMine = uid != null && uids.contains(uid);
          return GestureDetector(
            onTap: () => _toggleReaction(comment, emoji),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isMine
                    ? AppColors.vibrantPurple.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isMine
                      ? AppColors.vibrantPurple.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    '${uids.length}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isMine ? AppColors.vibrantPurple : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    ];
  }

  void _showReactionPicker(Comment comment) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Reaccionar',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _reactionEmojis.map((emoji) {
                final uids = comment.reactions[emoji] ?? [];
                final isMine = _currentUserId != null && uids.contains(_currentUserId);
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _toggleReaction(comment, emoji);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isMine
                          ? AppColors.vibrantPurple.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.07),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 28)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _toggleReaction(Comment comment, String emoji) {
    if (_currentUserId == null) return;
    HapticFeedback.lightImpact();
    _firebaseService.toggleCommentReaction(
      widget.post.id,
      comment.id,
      emoji,
      _currentUserId!,
    );
  }

  Widget _buildCommentInput() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Reply banner
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: _replyingTo == null
              ? const SizedBox.shrink()
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.vibrantPurple.withValues(alpha: 0.15),
                    border: Border(
                      top: BorderSide(color: AppColors.vibrantPurple.withValues(alpha: 0.3)),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.reply, size: 16, color: AppColors.cyanBright),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                            children: [
                              const TextSpan(text: 'Respondiendo a '),
                              TextSpan(
                                text: '@${_replyingTo!.authorName}',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.cyanBright,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _cancelReply,
                        child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
        ),
        // Text input row
        Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  focusNode: _inputFocusNode,
                  style: GoogleFonts.inter(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: _replyingTo != null
                        ? 'Responder a @${_replyingTo!.authorName}...'
                        : 'Escribe un comentario...',
                    hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.backgroundDark,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.vibrantPurple,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: _isPostingComment
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send, color: Colors.white, size: 20),
                  onPressed: _isPostingComment ? null : _submitComment,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
