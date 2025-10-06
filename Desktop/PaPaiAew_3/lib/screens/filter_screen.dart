import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/auth_service.dart';
import 'package:provider/provider.dart';

import 'search_screen(old).dart';

class FilterPage extends StatefulWidget {
  const FilterPage({super.key});

  @override
  State<FilterPage> createState() => FilterPageState();
}

class FilterPageState extends State<FilterPage> {
  final _formKey = GlobalKey<FormState>();
  String? _validationError;

  final List<String> _allProvinces = [
    "เชียงใหม่",
    "เชียงราย",
    "แม่ฮ่องสอน",
    "ลำปาง",
    "ลำพูน",
  ];

  final List<String> _allPlaceTypes = [
    "ที่พัก",
    "ร้านอาหาร",
    "ร้านกาแฟ",
    "ธรรมชาติ",
    "แหล่งช้อปปิ้ง",
    "ประวัติศาสตร์"
  ];

  final Map<String, bool> _selectedProvinces = {};
  final Map<String, bool> _selectedPlaceTypes = {};

  List<String> currentlyProvincedSelected = [];
  List<String> currentlyTypeSelected = [];

  @override
  // กำหนดค่าเริ่มต้นของแต่ละจังหวัดใน _selectedProvinces เป็น false ไปก่อน
  void initState() {
    super.initState();
    for (var province in _allProvinces) {
      _selectedProvinces[province] = false;
    }
    for (var placeType in _allPlaceTypes) {
      _selectedPlaceTypes[placeType] = false;
    }
  }

  // อัปเดต state เมื่อ checkbox ถูกเลือก
  void _onProvincedChanged(String provinceName, bool? _isChecked) {
    setState(() {
      // checkbox ของจังหวัดนั้น ๆ ถูกเช็คมั้ย ถ้าไม่ ให้ _isChecked เป็น false
      _selectedProvinces[provinceName] = _isChecked ?? false;
    });
    _fetchDataFromFirebase();
  }

  void _onPlaceTypeChanged(String placeType, bool? _isChecked) {
    setState(() {
      // checkbox ของประเภทนั้น ๆ ถูกเช็คมั้ย ถ้าไม่ ให้ _isChecked เป็น false
      _selectedPlaceTypes[placeType] = _isChecked ?? false;
    });
    _fetchDataFromFirebase();
  }

  void _fetchDataFromFirebase() {
    // จังหวัด
    _selectedProvinces.forEach((province, isSelected) {
      if (isSelected) {
        currentlyProvincedSelected.add(province);
      }
    });
    if (currentlyProvincedSelected.isNotEmpty) {
      print("this is currently selected: $currentlyProvincedSelected");
    }

    //ประเภท
    _selectedPlaceTypes.forEach((placeType, isSelected) {
      if (isSelected) {
        currentlyTypeSelected.add(placeType);
      }
    });

    if (currentlyTypeSelected.isNotEmpty) {
      print("this is currently selected: $currentlyTypeSelected");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Filter', style: TextStyle(color: Color(0xffffffff))),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              Column(
                children: <Widget>[
                  Text("จังหวัด"),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: _allProvinces.length,
                    itemBuilder: (context, index) {
                      final province = _allProvinces[index];
                      return CheckboxListTile(
                        title: Text(province),
                        value: _selectedProvinces[province],
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? isChecked) {
                          _onProvincedChanged(province, isChecked);
                        },
                      );
                    },
                  ),

                  Divider(),

                  Text('ประเภทของสถานที่'),
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: _allPlaceTypes.length,
                    itemBuilder: (context, index) {
                      final placeType = _allPlaceTypes[index];
                      return CheckboxListTile(
                        title: Text(placeType),
                        value: _selectedPlaceTypes[placeType],
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? isChecked) {
                          _onPlaceTypeChanged(placeType, isChecked);
                        },
                      );
                    },
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  if (currentlyProvincedSelected.isNotEmpty & currentlyTypeSelected.isNotEmpty) {
                    final List<String> selectedProvincesList =
                        _selectedProvinces.entries
                            .where(
                              (entry) => entry.value,
                            ) // กรองเอาเฉพาะรายการที่ value เป็น true
                            .map(
                              (entry) => entry.key,
                            ) // ดึงเฉพาะชื่อจังหวัดออกมา
                            .toList(); // แปลงเป็น List ใหม่

                    final List<String> selectedTypeList =
                        _selectedPlaceTypes.entries
                            .where(
                              (entry) => entry.value,
                            ) // กรองเอาเฉพาะรายการที่ value เป็น true
                            .map(
                              (entry) => entry.key,
                            ) // ดึงเฉพาะชื่อจังหวัดออกมา
                            .toList(); // แปลงเป็น List ใหม่

                    final Map<String, List<String>> filterResult = {
                      'provinces': selectedProvincesList,
                      'types': selectedTypeList,
                    };

                    print('provinces : ${filterResult['provinces']}');
                    print('types : ${filterResult['types']}');
                    Navigator.pop(context, filterResult);
                  } else {
                    showDialog(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            content: Text(
                              'กรุณาเลือกอย่างน้อย 1 ตัวเลือกในแต่ละหัวข้อ',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text('OK'),
                              ),
                            ],
                          ),
                    );
                  }
                },
                child: Text('Apply Filter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
