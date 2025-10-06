import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/auth_service.dart';
import 'main_screen.dart';
import 'login_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key}); 
  @override 
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthService? auth;
  Stream<User?>? user;
  @override
  
  void initState() {
    super.initState();
    auth = AuthService();
    user = auth?.authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: user, 
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return MainScreen();
        }
        return LoginScreen();
      }
      );
  }
}