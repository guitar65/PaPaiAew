import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'package:myapp/screens/auth_screen.dart'; 
import 'package:myapp/screens/main_screen.dart';
import 'package:myapp/service/auth_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder จะฟังการเปลี่ยนแปลงของ User? จาก StreamProvider ที่อยู่ข้างบน
    return StreamBuilder<User?>(
      stream: Provider.of<AuthService>(context, listen: false).authStateChanges(), // ใช้ Stream ตรงๆ จาก AuthService
      builder: (context, snapshot) {
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(), 
            ),
          );
        }
        
        else if (snapshot.hasData && snapshot.data != null) {
          print('AuthWrapper: User is logged in, navigating to MainScreen.');
          return const MainScreen(); 
        }
      
        else {
          print('AuthWrapper: User is NOT logged in, navigating to LoginScreen.');
          return const AuthScreen(); 
        }
      },
    );
  }
}