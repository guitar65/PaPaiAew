import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class UserProfile {
  final String uid;
  final Timestamp? createdAt;
  final Timestamp? lastLogin;
  final String email;
  final String? username;
  
  UserProfile({
    required this.uid,
    this.createdAt,
    this.lastLogin,
    required this.email,
    this.username,
  });

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    debugPrint('UserProfile.fromFirestore: Document ID: ${doc.id}, Exists: ${doc.exists}');
    if (!doc.exists || doc.data() == null) {
      debugPrint('UserProfile.fromFirestore: Document does not exist or has no data.');
      // คุณอาจจะ return UserProfile ที่มีค่า default หรือ throw error ตรงนี้ก็ได้
      // เพื่อให้แน่ใจว่ามันไม่ crash แต่ส่งค่าที่ไม่สมบูรณ์กลับไป
      return UserProfile(uid: doc.id, email: '', username: null); // หรือค่า default อื่นๆ
    }

    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // print('UserProfile.fromFirestore: Raw Data: $data'); // *** เพิ่มตรงนี้ ***
    // print('UserProfile.fromFirestore: username from data: ${data['username']}'); // *** เพิ่มตรงนี้ ***

    //  print('---user_profile---');
    //  print('username : ${data['username']}');

    return UserProfile(
      uid: doc.id,
      username: data['username'] as String?, // ตรวจสอบว่ามีค่า username หรือไม่
      email: data['email'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp?,
      lastLogin: data['lastLogin'] as Timestamp?,
    );
  }
}