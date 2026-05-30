import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/achievement.dart';

class AchievementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get all achievements
  Stream<List<Achievement>> getAchievements() {
    return _firestore
        .collection('achievements')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Achievement.fromFirestore(doc))
            .toList());
  }

  // Get achievement by ID
  Future<Achievement?> getAchievementById(String id) async {
    try {
      final doc = await _firestore.collection('achievements').doc(id).get();
      if (doc.exists) {
        return Achievement.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Get achievements by category
  Stream<List<Achievement>> getAchievementsByCategory(String category) {
    return _firestore
        .collection('achievements')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Achievement.fromFirestore(doc))
            .toList());
  }

  // Create achievement
  Future<String> createAchievement(Achievement achievement) async {
    try {
      final docRef = await _firestore
          .collection('achievements')
          .add(achievement.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Update achievement
  Future<void> updateAchievement(String id, Achievement achievement) async {
    try {
      await _firestore
          .collection('achievements')
          .doc(id)
          .update(achievement.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  // Delete achievement
  Future<void> deleteAchievement(String id) async {
    try {
      // Get achievement to delete images
      final achievement = await getAchievementById(id);
      if (achievement != null) {
        // Delete images from storage
        for (final url in achievement.imageUrls) {
          try {
            final ref = _storage.refFromURL(url);
            await ref.delete();
          } catch (e) {
            // Continue even if image deletion fails
          }
        }
      }
      await _firestore.collection('achievements').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Upload image
  Future<String> uploadImage(File file, String achievementId) async {
    try {
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = _storage.ref().child('achievements/$achievementId/$fileName');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }

  // Search achievements
  Stream<List<Achievement>> searchAchievements(String query) {
    return _firestore
        .collection('achievements')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Achievement.fromFirestore(doc))
            .where((achievement) =>
                achievement.title.toLowerCase().contains(query.toLowerCase()) ||
                achievement.description
                    .toLowerCase()
                    .contains(query.toLowerCase()))
            .toList());
  }
}

