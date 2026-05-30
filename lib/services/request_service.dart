import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/request.dart';
import '../models/comment.dart';

class RequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get all requests
  Stream<List<Request>> getRequests() {
    return _firestore
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Request.fromFirestore(doc)).toList());
  }

  // Get requests by user
  Stream<List<Request>> getRequestsByUser(String userId) {
    return _firestore
        .collection('requests')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Request.fromFirestore(doc)).toList());
  }

  // Get request by ID
  Future<Request?> getRequestById(String id) async {
    try {
      final doc = await _firestore.collection('requests').doc(id).get();
      if (doc.exists) {
        return Request.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Get requests by category
  Stream<List<Request>> getRequestsByCategory(String category) {
    return _firestore
        .collection('requests')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Request.fromFirestore(doc)).toList());
  }

  // Get requests by status
  Stream<List<Request>> getRequestsByStatus(RequestStatus status) {
    return _firestore
        .collection('requests')
        .where('status', isEqualTo: status.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Request.fromFirestore(doc)).toList());
  }

  // Get popular requests (most supported)
  Stream<List<Request>> getPopularRequests({int limit = 10}) {
    return _firestore
        .collection('requests')
        .orderBy('supportCount', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Request.fromFirestore(doc)).toList());
  }

  // Create request
  Future<String> createRequest(Request request) async {
    try {
      final docRef =
          await _firestore.collection('requests').add(request.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Update request
  Future<void> updateRequest(String id, Request request) async {
    try {
      await _firestore
          .collection('requests')
          .doc(id)
          .update(request.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  // Update request status
  Future<void> updateRequestStatus(String id, RequestStatus status) async {
    try {
      await _firestore.collection('requests').doc(id).update({
        'status': status.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Delete request
  Future<void> deleteRequest(String id) async {
    try {
      // Get request to delete images
      final request = await getRequestById(id);
      if (request != null) {
        // Delete images from storage
        for (final url in request.imageUrls) {
          try {
            final ref = _storage.refFromURL(url);
            await ref.delete();
          } catch (e) {
            // Continue even if image deletion fails
          }
        }
      }

      // Delete comments
      final comments = await _firestore
          .collection('comments')
          .where('requestId', isEqualTo: id)
          .get();
      for (final doc in comments.docs) {
        await doc.reference.delete();
      }

      await _firestore.collection('requests').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Support/Unsupport request
  Future<void> toggleSupport(String requestId, String userId) async {
    try {
      final docRef = _firestore.collection('requests').doc(requestId);
      final doc = await docRef.get();
      if (!doc.exists) return;

      final request = Request.fromFirestore(doc);
      final supporterIds = List<String>.from(request.supporterIds);

      if (supporterIds.contains(userId)) {
        supporterIds.remove(userId);
      } else {
        supporterIds.add(userId);
      }

      await docRef.update({
        'supporterIds': supporterIds,
        'supportCount': supporterIds.length,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Upload image
  Future<String> uploadImage(File file, String requestId) async {
    try {
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = _storage.ref().child('requests/$requestId/$fileName');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }

  // Comments
  Stream<List<Comment>> getComments(String requestId) {
    return _firestore
        .collection('comments')
        .where('requestId', isEqualTo: requestId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Comment.fromFirestore(doc)).toList());
  }

  Future<void> addComment(Comment comment) async {
    try {
      await _firestore.collection('comments').add(comment.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await _firestore.collection('comments').doc(commentId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Search requests
  Stream<List<Request>> searchRequests(String query) {
    return _firestore
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Request.fromFirestore(doc))
            .where((request) =>
                request.title.toLowerCase().contains(query.toLowerCase()) ||
                request.description
                    .toLowerCase()
                    .contains(query.toLowerCase()))
            .toList());
  }
}

