import 'package:flutter/material.dart';
import '../service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:myapp/models/user_profile.dart';

import 'set_interest_screen.dart';
import 'user_favorite_screen.dart';

const kProfileTopic = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.normal,
  color: Color(0xFF888888),
);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // โหมดเริ่มต้น
  int _selectedIndex = 0;
  final _tgbSelected = <bool>[true, false];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    // final UserProfile? userProfile = Provider.of<UserProfile?>(context);
    // final User? firebaseUser = Provider.of<User?>(context);

    // final String username = userProfile?.username ?? firebaseUser?.displayName ?? 'ไม่พบชื่อ';
    // final String email = userProfile?.email ?? firebaseUser?.email ?? 'ไม่พบอีเมล';

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Profile', style: TextStyle(color: Color(0xffffffff))),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Consumer<UserProfile?>(
                builder: (context, userProfile, child) {
                  return Consumer<User?>(
                    builder: (context, firebaseUser, child) {
                      final String username =
                          userProfile?.username ??
                          firebaseUser?.displayName ??
                          'ไม่พบชื่อ';
                      final String email =
                          userProfile?.email ??
                          firebaseUser?.email ??
                          'ไม่พบอีเมล';

                      // debugPrint('Consumer (Nested): Final username: $username');
                      return ProfilePic(username: username, email: email);
                    },
                  );
                },
              ),
            ),
            // ProfilePic(username: username, email: email),
            // const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Container(
                width: double.infinity,
                height: 40,
                color: Color(0xFFEDEDED),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20.0),
                child: const Text('General Settings', style: kProfileTopic),
              ),
            ),
            ProfileMenu(
              text: "ตั้งค่าหมวดหมู่ที่คุณสนใจ",
              iconData: Icons.star,
              iconColor: Colors.orange,
              press: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SetInterestPage()),
                );
              },
            ),
            ProfileMenu(
              text: "รายการที่คุณชื่นชอบ",
              iconData: Icons.favorite,
              iconColor: Colors.red,
              press: () {
                 Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserFavoritePage()),
                );
              },
            ),
            ProfileMenu(
              text: "Change Password",
              iconData: Icons.vpn_key_sharp,
              press: () {},
            ),

            Container(
              width: double.infinity,
              height: 40,
              color: Color(0xFFEDEDED),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20.0),
              child: const Text('Information', style: kProfileTopic),
            ),
            ProfileMenu(
              text: "About App",
              iconData: Icons.vpn_key_sharp,
              press: () {},
            ),
            ProfileMenu(
              text: "Terms & Conditions",
              iconData: Icons.vpn_key_sharp,
              press: () {},
            ),
            ProfileMenu(
              text: "Privacy Policy",
              iconData: Icons.vpn_key_sharp,
              press: () {},
            ),
            ProfileMenu(
              text: "Share This App",
              iconData: Icons.vpn_key_sharp,
              press: () {},
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFaca7b5),
                padding: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () async {
                try {
                  await authService.logout();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logged out successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error logging out: ${e.toString()}'),
                    ),
                  );
                }
              },
              child: Row(
                children: [
                  Icon(
                    Icons.exit_to_app,
                    color: const Color(0xFFaca7b5), // กำหนดสี
                    size: 22,
                  ),
                  SizedBox(width: 20),
                  Text(
                    'Log out',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // return Consumer<User?>(
    //   builder: (context, user, child) {
    //     if (user == null) {
    //       print(
    //         'ProfilePage: User is null, displaying loading or redirecting.',
    //       );
    //       return Scaffold(
    //         appBar: AppBar(title: Text('Profile')),
    //         body: Center(
    //           child: CircularProgressIndicator(),
    //         ), // แสดงโหลดดิ้งชั่วคราว
    //       );
    //     }

    //     final String email = user.email ?? 'No Email';
    //     final String username = user.displayName ?? 'No Username';

    //     print('ProfilePage: Email: $email, Username: $username');

    //     return Scaffold(

    //     );
    //   },
    // );
  }
}

class ProfilePic extends StatelessWidget {
  final String username;
  final String email;
  const ProfilePic({super.key, required this.username, required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const CircleAvatar(
          radius: 50.0,
          backgroundColor: Color.fromARGB(255, 84, 84, 84),
          child: Icon(
            Icons.person, // ไอคอนที่ต้องการแสดง
            size: 70.0,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 10),
        Text(
          username,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          email,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.normal),
        ),
      ],
    );
  }
}

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.text,
    required this.iconData,
    this.press,
    this.iconColor,
  });

  final String text;
  final IconData iconData;
  final VoidCallback? press;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFaca7b5),
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: press,
          child: Row(
            children: [
              Icon(
                iconData,
                color: iconColor ?? Color(0xFFaca7b5), // กำหนดสี
                size: 22,
              ),
              SizedBox(width: 20),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(color: Color(0xFF000000)),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Color(0xFFaca7b5)),
            ],
          ),
        ),
      ],
    );
  }
}
