import 'package:flutter/material.dart';

class AddPlacePage extends StatelessWidget {
  final String tripId;
  final String? dayId;

  const AddPlacePage({required this.tripId, this.dayId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('เพิ่มสถานที่')),
      body: Center(
        child: Text('หน้านี้ใช้สำหรับเพิ่มสถานที่ในทริป $tripId'),
      ),
    );
  }
}
