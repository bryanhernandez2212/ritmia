import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../models/user_profile.dart';
import '../models/post_model.dart';
import '../firebase_options.dart';


class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  late FirebaseAuth _auth;
  late FirebaseFirestore _firestore;
  late FirebaseStorage _storage;
  late FirebaseAnalytics _analytics;

  // Referencias a colecciones
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _postsCollection => _firestore.collection('posts');

  Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _storage = FirebaseStorage.instance;
      _analytics = FirebaseAnalytics.instance;

      print('Firebase inicializado correctamente');
    } catch (e) {
      print('Error al inicializar Firebase: $e');
    }
  }

  // ==================== AUTENTICACIÓN ====================

  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Loggear evento de analytics
      await _analytics.logLogin(
        loginMethod: 'email',
        parameters: {'source': 'app'},
      );

      return result;
    } on FirebaseAuthException catch (e) {
      print('Error en login: ${e.message}');
      rethrow;
    }
  }

  Future<UserCredential?> registerWithEmail(
    String email,
    String password,
    String username,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Crear perfil de usuario
      await _createUserProfile(result.user!.uid, username, email);

      // Loggear evento de analytics
      await _analytics.logSignUp(
        signUpMethod: 'email',
        parameters: {'source': 'app'},
      );

      return result;
    } on FirebaseAuthException catch (e) {
      print('Error en registro: ${e.message}');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _analytics.logLogin();
    } catch (e) {
      print('Error al cerrar sesión: $e');
    }
  }

  // ==================== PERFIL DE USUARIO ====================

  Future<void> updateUserInstrument(String uid, String instrument) async {
    try {
      await _usersCollection.doc(uid).update({
        'instruments': FieldValue.arrayUnion([instrument]),
      });
    } catch (e) {
      print('Error al actualizar instrumento: $e');
      rethrow;
    }
  }

  Future<void> updateUserProfileSetup(String uid, int age, String skillLevel) async {
    try {
      await _usersCollection.doc(uid).update({
        'age': age,
        'skillLevel': skillLevel,
      });
    } catch (e) {
      print('Error al actualizar perfil de setup: $e');
      rethrow;
    }
  }

  Future<void> _createUserProfile(
    String uid,
    String username,
    String email,
  ) async {
    try {
      await _usersCollection.doc(uid).set({
        'username': username,
        'email': email,
        'displayName': username,
        'createdAt': FieldValue.serverTimestamp(),
        'level': 1,
        'experience': 0,
        'streak': 0,
        'badges': [],
        'instruments': [],
        'lastActiveDate': FieldValue.serverTimestamp(),
        'completedLevels': [],
      });
    } catch (e) {
      print('Error al crear perfil: $e');
    }
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return UserProfile(
          username: data['username'] ?? '',
          displayName: data['displayName'] ?? '',
          level: data['level'] ?? 1,
          experience: data['experience'] ?? 0,
          streak: data['streak'] ?? 0,
          badges: List<String>.from(data['badges'] ?? []),
          instruments: List<String>.from(data['instruments'] ?? []),
          age: data['age'],
          skillLevel: data['skillLevel'],
          lastActiveDate: data['lastActiveDate'] != null 
              ? (data['lastActiveDate'] as Timestamp).toDate() 
              : null,
          completedLevels: (data['completedLevels'] != null) 
              ? List<int>.from(data['completedLevels']) 
              : [],
        );
      }
    } catch (e) {
      print('Error al obtener perfil: $e');
    }
    return null;
  }

  Future<void> updateStreak(String uid) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();
      if (!doc.exists) return;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      DateTime now = DateTime.now();
      DateTime today = DateTime(now.year, now.month, now.day);

      Timestamp? lastActiveTs = data['lastActiveDate'] as Timestamp?;

      if (lastActiveTs == null) {
        await _usersCollection.doc(uid).update({
          'streak': 1,
          'lastActiveDate': FieldValue.serverTimestamp(),
        });
        return;
      }

      DateTime lastActive = lastActiveTs.toDate();
      DateTime lastActiveDate = DateTime(lastActive.year, lastActive.month, lastActive.day);

      int diffDays = today.difference(lastActiveDate).inDays;

      if (diffDays == 0) {
        // Ya entró hoy
        return;
      } else if (diffDays == 1) {
        // Consecutivo: sube racha
        await _usersCollection.doc(uid).update({
          'streak': FieldValue.increment(1),
          'lastActiveDate': FieldValue.serverTimestamp(),
        });
      } else if (diffDays <= 3) {
        // Periodo de gracia: racha se mantiene, pero actualizamos fecha
        await _usersCollection.doc(uid).update({
          'lastActiveDate': FieldValue.serverTimestamp(),
        });
      } else {
        // Pasaron más de 3 días: se reinicia
        await _usersCollection.doc(uid).update({
          'streak': 1,
          'lastActiveDate': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error al actualizar racha: $e');
    }
  }

  // ==================== COMUNIDAD (POSTS Y COMENTARIOS) ====================

  Future<void> createPost(String content, {File? imageFile}) async {
    final user = await getCurrentUser();
    if (user == null) return;
    
    final profile = await getUserProfile(user.uid);
    final authorName = profile?.displayName.isNotEmpty == true 
        ? profile!.displayName 
        : (profile?.username.isNotEmpty == true ? profile!.username : 'Músico');

    try {
      String? imageUrl;

      // Upload image to Firebase Storage if provided
      if (imageFile != null) {
        final fileName = 'posts/${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final ref = _storage.ref().child(fileName);
        await ref.putFile(imageFile);
        imageUrl = await ref.getDownloadURL();
      }

      await _postsCollection.add({
        'authorId': user.uid,
        'authorName': authorName,
        'content': content,
        'imageUrl': imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
        'likes': [],
        'commentCount': 0,
        'sharesCount': 0,
      });
    } catch (e) {
      print('Error al crear post: $e');
      rethrow;
    }
  }

  Stream<QuerySnapshot> getPostsStream() {
    return _postsCollection.orderBy('timestamp', descending: true).snapshots();
  }

  Future<void> deletePost(Post post) async {
    try {
      // Delete image from Storage if it exists
      if (post.imageUrl != null && post.imageUrl!.isNotEmpty) {
        try {
          final ref = _storage.refFromURL(post.imageUrl!);
          await ref.delete();
        } catch (_) {
          // Ignore storage deletion errors (file may not exist)
        }
      }
      await _postsCollection.doc(post.id).delete();
    } catch (e) {
      print('Error al eliminar post: $e');
      rethrow;
    }
  }

  Future<void> toggleLike(String postId, String uid) async {
    try {
      final docRef = _postsCollection.doc(postId);
      final doc = await docRef.get();
      if (!doc.exists) return;

      final likes = List<String>.from(doc.get('likes') ?? []);
      if (likes.contains(uid)) {
        await docRef.update({
          'likes': FieldValue.arrayRemove([uid])
        });
      } else {
        await docRef.update({
          'likes': FieldValue.arrayUnion([uid])
        });
      }
    } catch (e) {
      print('Error al toggle like: $e');
    }
  }

  Future<void> addComment(
    String postId,
    String content, {
    String? replyToId,
    String? replyToName,
  }) async {
    final user = await getCurrentUser();
    if (user == null) return;
    
    final profile = await getUserProfile(user.uid);
    final authorName = profile?.displayName.isNotEmpty == true 
        ? profile!.displayName 
        : (profile?.username.isNotEmpty == true ? profile!.username : 'Músico');

    try {
      final docRef = _postsCollection.doc(postId).collection('comments').doc();
      await docRef.set({
        'postId': postId,
        'authorId': user.uid,
        'authorName': authorName,
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
        'reactions': {},
        'replyToId': replyToId,
        'replyToName': replyToName,
      });

      // Incrementar commentCount en el post
      await _postsCollection.doc(postId).update({
        'commentCount': FieldValue.increment(1)
      });
    } catch (e) {
      print('Error al agregar comentario: $e');
      rethrow;
    }
  }

  Stream<QuerySnapshot> getCommentsStream(String postId) {
    return _postsCollection.doc(postId).collection('comments').orderBy('timestamp', descending: false).snapshots();
  }

  Future<void> toggleCommentReaction(
    String postId,
    String commentId,
    String emoji,
    String uid,
  ) async {
    try {
      final docRef = _postsCollection
          .doc(postId)
          .collection('comments')
          .doc(commentId);
      final doc = await docRef.get();
      if (!doc.exists) return;

      final data = doc.data() as Map<String, dynamic>;
      final rawReactions = Map<String, dynamic>.from(data['reactions'] ?? {});
      final uids = List<String>.from(rawReactions[emoji] ?? []);

      if (uids.contains(uid)) {
        await docRef.update({'reactions.$emoji': FieldValue.arrayRemove([uid])});
      } else {
        await docRef.update({'reactions.$emoji': FieldValue.arrayUnion([uid])});
      }
    } catch (e) {
      print('Error al togglear reacción: $e');
    }
  }

  Future<void> incrementShare(String postId) async {
    try {
      await _postsCollection.doc(postId).update({
        'sharesCount': FieldValue.increment(1)
      });
    } catch (e) {
      print('Error al incrementar share: $e');
    }
  }

  Future<Map<String, dynamic>> addExperience(String uid, int xpAmount) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();
      if (!doc.exists) return {'levelUp': false, 'newLevel': 1};

      int currentXp = (doc.get('experience') ?? 0) as int;
      int currentLevel = (doc.get('level') ?? 1) as int;

      int newXp = currentXp + xpAmount;
      int newLevel = (newXp / 100).floor() + 1;
      bool levelUp = newLevel > currentLevel;

      await _usersCollection.doc(uid).update({
        'experience': newXp,
        'level': newLevel,
      });

      return {
        'levelUp': levelUp,
        'newXp': newXp,
        'newLevel': newLevel,
      };
    } catch (e) {
      print('Error al agregar experiencia: $e');
      rethrow;
    }
  }

  Future<void> completeLevel(String uid, int levelIndex) async {
    try {
      await _usersCollection.doc(uid).update({
        'completedLevels': FieldValue.arrayUnion([levelIndex]),
      });
    } catch (e) {
      print('Error al completar nivel: $e');
    }
  }
}
