import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../service/database.dart';
import 'planning_trip_screen.dart';
import 'main_screen.dart';

class TripPage extends StatefulWidget {
  const TripPage({super.key});

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  String? userId = FirebaseAuth.instance.currentUser?.uid;

  late TextEditingController createController;
  late TextEditingController renameController;

  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now().add(Duration(days: 3)),
  );

  Stream? tripStream;

  // ------------------------ สำหรับความสนใจ ------------------------
  List<String> allInterests = [
    "ธรรมชาติ",
    "ที่พัก",
    "ร้านอาหาร",
    "ร้านกาแฟ",
    "แหล่งช้อปปิ้ง",
    "ประวัติศาสตร์"
  ];
  List<String> selectedInterests = [];

  @override
  void initState() {
    super.initState();
    createController = TextEditingController();
    renameController = TextEditingController();
    loadTrips();
  }

  @override
  void dispose() {
    createController.dispose();
    renameController.dispose();
    super.dispose();
  }

  void loadTrips() async {
    tripStream = DatabaseMethod().getAllTrip();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("แผนการเดินทาง"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            children: [
              SizedBox(height: 16),
              tripList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: createTrip,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget tripList() {
    return StreamBuilder(
      stream: tripStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];
            String documentId = ds.id;
            String tripName = ds["name"];

            return GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PlanningTripScreen(trip_id: documentId),
                  ),
                );
                if (result != null && result is int) {
                  final mainState =
                      context.findAncestorStateOfType<MainScreenState>();
                  mainState?.changeTab(result);
                }
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        "https://picsum.photos/seed/${ds.id}/600/300",
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tripName,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.place,
                                      color: Colors.red, size: 18),
                                  SizedBox(width: 4),
                                  Text("คิดดูก่อน"),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.location_city,
                                      color: Colors.blue, size: 18),
                                  SizedBox(width: 4),
                                  Text("เชียงใหม่"),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.location_on_outlined,
                                      color: Colors.blueGrey, size: 18),
                                  SizedBox(width: 4),
                                  Text("เชียงราย"),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 16,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.today, size: 16, color: Colors.grey),
                                  SizedBox(width: 4),
                                  Text("วันที่ 1-2: 10 สถานที่"),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.today_outlined,
                                      size: 16, color: Colors.grey),
                                  SizedBox(width: 4),
                                  Text("วันที่ 3: 5 สถานที่"),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  renameController.text = tripName;
                                  editTripName(documentId);
                                },
                                child: Icon(Icons.edit, color: Colors.grey[700]),
                              ),
                              SizedBox(width: 16),
                              GestureDetector(
                                onTap: () => deleteTrip(documentId, tripName),
                                child: Icon(Icons.delete, color: Colors.red),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ------------------------ สร้างทริป ------------------------
  Future<void> createTrip() => showDialog(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              scrollable: true,
              title: Text("สร้างทริปใหม่"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: createController,
                      decoration: InputDecoration(
                        labelText: "ชื่อทริป",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),
                    const Text(
                      "เลือกความสนใจของคุณ:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: allInterests.map((interest) {
                        final isSelected = selectedInterests.contains(interest);
                        return FilterChip(
                          label: Text(interest),
                          selected: isSelected,
                          selectedColor: Colors.deepPurple,
                          checkmarkColor: Colors.white,
                          backgroundColor: Colors.grey[200],
                          onSelected: (selected) {
                            setStateDialog(() {
                              if (selected) {
                                selectedInterests.add(interest);
                              } else {
                                selectedInterests.remove(interest);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final newRange = await showDateRangePicker(
                                context: context,
                                initialDateRange: dateRange,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (newRange != null) {
                                setState(() => dateRange = newRange);
                                setStateDialog(() {});
                              }
                            },
                            child: Text(
                                "${dateRange.start.day}/${dateRange.start.month}/${dateRange.start.year}"),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final newRange = await showDateRangePicker(
                                context: context,
                                initialDateRange: dateRange,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (newRange != null) {
                                setState(() => dateRange = newRange);
                                setStateDialog(() {});
                              }
                            },
                            child: Text(
                                "${dateRange.end.day}/${dateRange.end.month}/${dateRange.end.year}"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    if (createController.text.isEmpty) {
                      Fluttertoast.showToast(
                          msg: "กรุณากรอกชื่อทริป",
                          backgroundColor: Colors.red,
                          textColor: Colors.white);
                      return;
                    }

                    Map<String, dynamic> tripData = {
                      "name": createController.text,
                      "userId": userId,
                      "start_date": dateRange.start,
                      "end_date": dateRange.end,
                      "createdAt": FieldValue.serverTimestamp(),
                      "interests": selectedInterests,
                    };

                    await DatabaseMethod().createNewTrip(tripData);

                    Fluttertoast.showToast(
                      msg: "สร้างทริปเรียบร้อย",
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                    );

                    Navigator.pop(context);
                  },
                  child: Text("ตกลง"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("ยกเลิก"),
                ),
              ],
            );
          },
        ),
      );

  // ------------------------ แก้ไขชื่อทริป ------------------------
  Future<void> editTripName(String docId) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("แก้ไขชื่อทริป"),
          content: TextField(
            controller: renameController,
            decoration: InputDecoration(hintText: "ชื่อใหม่"),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await DatabaseMethod()
                    .updateTripName({"name": renameController.text}, docId);
                Fluttertoast.showToast(msg: "อัปเดตชื่อทริปแล้ว");
                Navigator.pop(context);
              },
              child: Text("ตกลง"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("ยกเลิก"),
            ),
          ],
        ),
      );

  // ------------------------ ลบทริป ------------------------
  Future<void> deleteTrip(String docId, String tripName) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("ลบทริป"),
          content: Text("คุณต้องการลบทริป '$tripName' หรือไม่?"),
          actions: [
            TextButton(
              onPressed: () async {
                await DatabaseMethod().deleteTrip(docId);
                Fluttertoast.showToast(msg: "ลบทริปเรียบร้อย");
                Navigator.pop(context);
              },
              child: Text("ใช่"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("ไม่"),
            ),
          ],
        ),
      );
}
