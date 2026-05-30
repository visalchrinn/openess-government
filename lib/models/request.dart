import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus {
  pending,
  inProgress,
  completed,
  rejected,
}

class Request {
  final String id;
  final String title;
  final String description;
  final String category;
  final String? location;
  final List<String> imageUrls;
  final RequestStatus status;
  final String userId;
  final String userName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> supporterIds;
  final int supportCount;
  final Map<String, dynamic>? metadata;

  Request({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.location,
    required this.imageUrls,
    required this.status,
    required this.userId,
    required this.userName,
    required this.createdAt,
    this.updatedAt,
    required this.supporterIds,
    required this.supportCount,
    this.metadata,
  });

  factory Request.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Request(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'],
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      status: RequestStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => RequestStatus.pending,
      ),
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      supporterIds: List<String>.from(data['supporterIds'] ?? []),
      supportCount: data['supportCount'] ?? 0,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'imageUrls': imageUrls,
      'status': status.name,
      'userId': userId,
      'userName': userName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'supporterIds': supporterIds,
      'supportCount': supportCount,
      'metadata': metadata,
    };
  }

  Request copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    List<String>? imageUrls,
    RequestStatus? status,
    String? userId,
    String? userName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? supporterIds,
    int? supportCount,
    Map<String, dynamic>? metadata,
  }) {
    return Request(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      imageUrls: imageUrls ?? this.imageUrls,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      supporterIds: supporterIds ?? this.supporterIds,
      supportCount: supportCount ?? this.supportCount,
      metadata: metadata ?? this.metadata,
    );
  }
}

