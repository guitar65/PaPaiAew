import 'package:flutter/material.dart';
import 'package:myapp/screens/planning_trip_screen.dart';
import '../service/auth_service.dart';

import '../screens/home_screen.dart';
import 'search_screen.dart';
import '../screens/trip_screen.dart';
import '../screens/profile_screen.dart';
import 'planning_trip_screen.dart';

const kHomeStyle = TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.bold,
  color: Colors.blue,
);

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override

  MainScreenState createState() => MainScreenState();

}

class MainScreenState extends State<MainScreen> {

  final List<Widget> pages = [
    const HomePage(), // ควรเป็น const ถ้าไม่มีค่าที่เปลี่ยนแปลง
    const SearchPage(),
    const TripPage(),
    const ProfilePage(), // สร้างตรงนี้เพียงครั้งเดียว
  ];

  int itemIndex = 0;

  void changeTab(int index) {
    setState(() {
      itemIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      body: IndexedStack( // ใช้ IndexedStack เพื่อแสดงเฉพาะหน้าที่เลือก
        index: itemIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            label: 'Home',
            icon: Icon(Icons.home),
          ), 
          BottomNavigationBarItem(
            label: 'Search',
            icon: Icon(Icons.search),
          ),
          BottomNavigationBarItem(
            label: 'Trip',
            icon: Icon(Icons.work_outlined),
          ),
          BottomNavigationBarItem(
            label: 'Profile',
            icon: Icon(Icons.account_circle),
          ),
        ],
        currentIndex: itemIndex,
        onTap: (index) {
          setState(() {
            itemIndex = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: const Color.fromARGB(255, 79, 52, 91),
        unselectedItemColor: const Color.fromARGB(255, 167, 167, 167),
      ),
      );
  }
}