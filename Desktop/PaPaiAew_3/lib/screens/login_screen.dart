import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../service/auth_service.dart';
import '../screens/main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  bool _isRegister = false;
  bool _isShowingPassword = true;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController usernameController = TextEditingController();

  late StreamController<String?> errorController;
  late Stream<String?> errorStream;

  @override
  void initState() {
    super.initState();
    errorController = StreamController<String?>.broadcast();
    errorStream = errorController.stream;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    errorController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: size.height * 0.08),
            // โลโก้
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5)),
                ],
              ),
              child: Center(
                child: Image.asset('assets/images/logo.png', width: 140),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "PaPaiAew",
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D2551)),
            ),
            const SizedBox(height: 6),
            const Text(
              "ป่าไปแล้ว",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            _buildErrorText(),
            const SizedBox(height: 25),

            // ฟอร์ม
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF3D2551),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white))
                  : Column(
                      children: [
                        TextField(
                          controller: emailController,
                          decoration: const InputDecoration(
                              labelText: "อีเมล",
                              labelStyle: TextStyle(color: Colors.white70)),
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) => errorController.add(null),
                        ),
                        const SizedBox(height: 15),
                        if (_isRegister)
                          Column(
                            children: [
                              TextField(
                                controller: usernameController,
                                decoration: const InputDecoration(
                                    labelText: "ชื่อผู้ใช้",
                                    labelStyle: TextStyle(color: Colors.white70)),
                                style: const TextStyle(color: Colors.white),
                                onChanged: (value) => errorController.add(null),
                              ),
                              const SizedBox(height: 15),
                            ],
                          ),
                        Stack(
                          children: [
                            TextField(
                              controller: passwordController,
                              decoration: const InputDecoration(
                                  labelText: "รหัสผ่าน",
                                  labelStyle: TextStyle(color: Colors.white70)),
                              style: const TextStyle(color: Colors.white),
                              obscureText: _isShowingPassword,
                              onChanged: (value) => errorController.add(null),
                            ),
                            Positioned(
                              right: 0,
                              top: 12,
                              child: GestureDetector(
                                child: Icon(
                                  _isShowingPassword
                                      ? Icons.visibility_off
                                      : Icons.remove_red_eye,
                                  color: Colors.white70,
                                ),
                                onTap: () {
                                  setState(() =>
                                      _isShowingPassword = !_isShowingPassword);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),

                        // ปุ่ม Login / Register
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await _handleSubmit(authService);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9C4D97),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              _isRegister ? "ลงทะเบียน" : "เข้าสู่ระบบ",
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // สลับโหมด
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _isRegister = !_isRegister;
                                errorController.add(null);
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(
                                  color: Color(0xFF9C4D97), width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _isRegister ? "กลับไปหน้าเข้าสู่ระบบ" : "สร้างบัญชี",
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // ล้างข้อมูล
                        TextButton(
                          onPressed: () {
                            emailController.clear();
                            passwordController.clear();
                            usernameController.clear();
                            errorController.add(null);
                          },
                          child: const Text("ล้างข้อมูล",
                              style: TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorText() {
    return StreamBuilder<String?>(
      stream: errorStream,
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              snapshot.data!,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _handleSubmit(AuthService authService) async {
    setState(() => _isLoading = true);
    try {
      final user = _isRegister
          ? await authService.createUserWithEmail(
              emailController.text.trim(),
              usernameController.text.trim(),
              passwordController.text.trim())
          : await authService.loginWithEmail(
              emailController.text.trim(), passwordController.text.trim());

      if (user != null && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${_isRegister ? 'ลงทะเบียน' : 'เข้าสู่ระบบ'} สำเร็จ!'),
          ),
        );
      }
    } catch (e) {
      errorController.add(getErrorMessage(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String getErrorMessage(String errorText) {
    List<String> result = errorText.split("] ");
    return result.last;
  }
}
