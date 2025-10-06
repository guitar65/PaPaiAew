import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  User? get currentUser => auth.currentUser;

  Future<void> _saveOrUpdateUserData(User user) async {
    final userDocRef = firestore.collection('users').doc(user.uid);

    Map<String, dynamic> userData = {
      'email': user.email,
      'username':
          user.displayName ??
          user.email?.split('@')[0] ??
          'New User', // ชื่อผู้ใช้เบื้องต้น
      'createdAt': FieldValue.serverTimestamp(), // บันทึกเมื่อสร้างครั้งแรก
      'lastLogin': FieldValue.serverTimestamp(), // อัปเดตทุกครั้งที่ Login
    };
    try {
      await userDocRef.set(
        userData,
        SetOptions(merge: true),
      ); // ใช้ merge: true เพื่ออัปเดตหรือสร้างใหม่
      print('User data saved/updated successfully for UID: ${user.uid}');
    } catch (e) {
      print('Error saving/updating user data: $e');
      rethrow; // โยน Error กลับไปให้ Caller จัดการ
    }
  }

  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;

      if (user != null) {
        // อัปเดตข้อมูล 'lastLogin' หรือข้อมูลอื่นๆ เมื่อ Login สำเร็จ
        await _saveOrUpdateUserData(user);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error during sign-in: ${e.message}');
      return null;
    } catch (e) {
      print('Error during sign-in: $e');
      rethrow;
    }
  }

  Future<User?> createUserWithEmail(
    String email,
    String username,
    String password,
  ) async {
    try {
      print('AuthService: Received password with length: ${password.length}');
      print('AuthService: Received password: "$password"');
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;

      if (user != null) {
        // อัปเดต displayName ทันทีหลังจากสร้างผู้ใช้
        await user.updateDisplayName(username);
        await user.reload();
        // บันทึกข้อมูลผู้ใช้ลง Firestore
        await _saveOrUpdateUserData(user);
        user = auth.currentUser;

        // await firestore.collection('userProfiles').doc(user?.uid).set({
        //   'username': username,
        //   'email': email,
        //   'createdAt': FieldValue.serverTimestamp(),
        //   // เพิ่มข้อมูลอื่นๆ ที่ต้องการเก็บ
        // });
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error during registration: ${e.message}');
      return null;
    } catch (e) {
      print('Error during registration: $e');
      rethrow;
    }
  }

  Stream<User?> authStateChanges() {
    return auth.authStateChanges();
  }

  Future<void> login() async {
    try {
      await auth.signInAnonymously();
    } catch (e) {
      throw FirebaseAuthException(code: e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Stream<User?> get user => auth.authStateChanges();
}
