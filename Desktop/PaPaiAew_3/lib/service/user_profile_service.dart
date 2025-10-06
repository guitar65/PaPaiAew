import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/user_profile.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// คืน Stream<UserProfile?> ที่อัปเดตทุกครั้งเมื่อ Firestore มีการเปลี่ยนแปลง
  Stream<UserProfile?> streamUserProfile(String uid) {
    // สร้าง StreamController แบบ broadcast สำหรับหลาย listener
    final controller = StreamController<UserProfile?>.broadcast();

    final subscription = _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .distinct()
        .listen(
      (snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          final userProfile = UserProfile.fromFirestore(snapshot);
          controller.add(userProfile);
        } else {
          controller.add(null);
        }
      },
      onError: (error) {
        controller.addError(error);
      },
      onDone: () {
        controller.close();
      },
    );

    // เมื่อ listener ยกเลิก subscription
    controller.onCancel = () {
      subscription.cancel();
    };

    return controller.stream;
  }
}
