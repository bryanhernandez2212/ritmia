import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:share_plus/share_plus.dart';
import '../../theme/app_colors.dart';
import '../../models/post_model.dart';
import '../../services/firebase_service.dart';
import '../../widgets/create_post_sheet.dart';
import 'post_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('es', timeago.EsMessages());
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _firebaseService.getCurrentUser();
    if (mounted && user != null) {
      setState(() {
        _currentUserId = user.uid;
      });
    }
  }

  void _showCreatePostSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreatePostSheet(),
    );
  }

  void _sharePost(Post post) async {
    await _firebaseService.incrementShare(post.id);
    final shareText = 'Mira lo que publicó ${post.authorName} en Ritmia 🎸:\n\n"${post.content}"';
    await Share.share(shareText);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildFeed()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostSheet,
        backgroundColor: AppColors.brightOrange,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Comunidad',
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getPostsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error al cargar', style: TextStyle(color: Colors.white)));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppColors.vibrantPurple));
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Text(
              'No hay publicaciones aún. ¡Sé el primero!',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final post = Post.fromFirestore(docs[index]);
            return _buildPostCard(post);
          },
        );
      },
    );
  }

  Widget _buildPostCard(Post post) {
    final isLikedByMe = _currentUserId != null && post.likes.contains(_currentUserId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.electricBlue.withOpacity(0.2),
                  child: Text(
                    post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'M',
                    style: const TextStyle(color: AppColors.electricBlue),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'hace ${timeago.format(post.timestamp, locale: 'es')}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (_currentUserId != null && post.authorId == _currentUserId)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.textSecondary, size: 20),
                    color: AppColors.surfaceDark,
                    onSelected: (value) async {
                      if (value == 'delete') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.surfaceDark,
                            title: Text('Eliminar publicación', style: GoogleFonts.outfit(color: Colors.white)),
                            content: Text('¿Estás seguro de que quieres eliminar esta publicación?', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text('Cancelar', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text('Eliminar', style: GoogleFonts.inter(color: AppColors.errorRed, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && mounted) {
                          await _firebaseService.deletePost(post);
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 18),
                            const SizedBox(width: 8),
                            Text('Eliminar', style: GoogleFonts.inter(color: AppColors.errorRed)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              post.content,
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.9),
                height: 1.5,
              ),
            ),
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  post.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      color: AppColors.surfaceDark,
                      child: const Center(child: CircularProgressIndicator(color: AppColors.vibrantPurple)),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (_currentUserId != null) {
                      _firebaseService.toggleLike(post.id, _currentUserId!);
                    }
                  },
                  child: _buildAction(
                    isLikedByMe ? Icons.favorite : Icons.favorite_border,
                    '${post.likes.length}',
                    iconColor: isLikedByMe ? AppColors.errorRed : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
                    );
                  },
                  child: _buildAction(
                    Icons.chat_bubble_outline,
                    '${post.commentCount}',
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _sharePost(post),
                  child: _buildAction(
                    Icons.share_outlined,
                    '${post.sharesCount > 0 ? post.sharesCount : ''}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(IconData icon, String count, {Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? AppColors.textSecondary, size: 20),
        const SizedBox(width: 6),
        if (count.isNotEmpty)
          Text(
            count,
            style: GoogleFonts.inter(
              color: iconColor ?? AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
      ],
    );
  }
}
