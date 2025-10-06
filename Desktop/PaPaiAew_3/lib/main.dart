import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:myapp/service/auth_service.dart';
import 'package:myapp/service/auth_wrapper.dart';
import 'package:provider/provider.dart';
import 'package:myapp/service/user_profile_service.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'firebase_options.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


import 'LLM/test.dart';

import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  Provider.debugCheckInvalidValueType = null;
  await dotenv.load(fileName: ".env");

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (context) => AuthService()),

        StreamProvider<User?>(
          create: (context) {
            final authService = Provider.of<AuthService>(
              context,
              listen: false,
            );
            // debugPrint(
            //   'MultiProvider: StreamProvider<User?> created. Listening to authStateChanges.',
            // );
            return authService.authStateChanges();
          },
          initialData: null,
        ),

        StreamProvider<UserProfile?>(
          create: (context) {
            // อ่านค่า User? จาก Provider ตัวก่อนหน้า
            final user =
                context
                    .watch<
                      User?
                    >(); // ใช้ context.watch เพื่อให้มัน rebuild เมื่อ User? เปลี่ยน

            // debugPrint(
            //   'StreamProvider<UserProfile?> create: User is NULL? ${user == null}',
            // );
            if (user == null) {
              // debugPrint(
              //   'StreamProvider: User is null, returning Stream.value(null) for UserProfile.',
              // );
              // ถ้า user เป็น null, ให้คืน Stream ที่จะปล่อยค่า null ออกมา
              return Stream<UserProfile?>.value(null);
            } else {
              // debugPrint(
              //   'StreamProvider: User is not null (${user.uid}), returning UserProfileService stream.',
              // );
              // ถ้า user ไม่ใช่ null, คืน Stream จาก UserProfileService
              return UserProfileService().streamUserProfile(user.uid);
            }
          },
          initialData: null, // ค่าเริ่มต้นสำหรับ UserProfile?
        ),
      ],
      child: Builder(
        // เพิ่ม Builder เพื่อให้เข้าถึง Provider ตัวแรกได้
        builder: (context) {
          return MultiProvider(
            // MultiProvider ซ้อนกัน เพื่อให้ Provider ตัวหลังสามารถเข้าถึงตัวแรกได้
            providers: [
              // ProxyProvider ตัวนี้จะรับ User? และคืนค่าเป็น Stream<UserProfile?>
              ProxyProvider<User?, Stream<UserProfile?>>(
                update: (context, user, previousUserProfileStream) {
                  // debugPrint(
                  //   'MultiProvider (Nested): ProxyProvider - User for UserProfileStream is NULL? ${user == null}',
                  // );
                  if (user == null) {
                    // debugPrint(
                    //   'MultiProvider (Nested): ProxyProvider - User is null, returning Stream<UserProfile?>.value(null).',
                    // );
                    return Stream<UserProfile?>.value(null);
                  } else {
                    // debugPrint(
                    //   'MultiProvider (Nested): ProxyProvider - User is not null (${user.uid}), returning UserProfileService stream.',
                    // );
                    return UserProfileService().streamUserProfile(user.uid);
                  }
                },
                // initialData ไม่จำเป็นสำหรับ ProxyProvider ที่ update คืนค่าเป็น Stream
              ),
              // StreamProvider ตัวนี้จะรับ Stream<UserProfile?> และ provide UserProfile?
              StreamProvider<UserProfile?>(
                create: (context) {
                  final Stream<UserProfile?> userProfileStream =
                      Provider.of<Stream<UserProfile?>>(context, listen: false);
                  // debugPrint(
                  //   'MultiProvider (Nested): StreamProvider (UserProfile) created. Listening to userProfileStream.',
                  // );
                  return userProfileStream;
                },
                initialData: null, // Initial data for UserProfile?
              ),
            ],
            child:
                const MyAppWrapper(), // เราจะย้าย MyApp เข้าไปใน MyAppWrapper
          );
        },
      ),
    ),
  );
}

class MyAppWrapper extends StatelessWidget {
  const MyAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const MyApp();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // final authService = Provider.of<AuthService>(context, listen: false);

    return MaterialApp(
      title: 'Firebase Auth',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        primaryTextTheme: const TextTheme(
          // เพิ่ม const
          headlineLarge: TextStyle(color: Colors.white),
        ),
      ),
      home: const AuthWrapper(), // ควรเป็น const
    );
  }
}




// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter With Firebase Demo',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       home: const MyHomePage(title: 'Flutter Demo Home Page'),
//     );
//   }
// }

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});

//   final String title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   Database db = Database();

//   @override
//   Widget build(BuildContext context) {

//     return Scaffold(
//       appBar: AppBar(
        
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        
//         title: Text('Test'),
//       ),
//       // body: Center(

//       //   child: FutureBuilder<String>(
//       //     // future: db.getData(path: '/users/1'),
//       //     // builder: (context, snapshot) {
//       //     //   if (snapshot.hasData) {
//       //     //     print(snapshot.data.toString());
//       //     //     return Text('Data from Firestore: ${snapshot.data}');
//       //     //   }
//       //     //   return const CircularProgressIndicator();
//       //     // },
//       //   ),
//       // ),
     
//     );
//   }
// }
