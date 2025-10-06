// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:myapp/screens/detail_screen.dart';
import 'package:myapp/service/database.dart';
import 'package:myapp/service/scoring_service.dart';

class PlanningTripScreen extends StatefulWidget {
  final String? trip_id;

  const PlanningTripScreen({super.key, required this.trip_id});

  @override
  State<PlanningTripScreen> createState() => _PlanningTripScreenState();
}

class _PlanningTripScreenState extends State<PlanningTripScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  TimeOfDay selectedTime = TimeOfDay.now();
  String? trip_id;

  final List<String> allProvinces = [
    'เชียงใหม่',
    'เชียงราย',
    'ลำพูน',
    'ลำปาง',
    'แม่ฮ่องสอน',
  ];

  // ตัวอย่างความสนใจผู้ใช้
  final List<String> userInterests = ["ธรรมชาติ", "วัฒนธรรม", "อาหาร"];

  @override
  void initState() {
    super.initState();
    trip_id = widget.trip_id;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("รายละเอียดทริป"),
        backgroundColor: Colors.teal[400],
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: DatabaseMethod().getTripDetails(trip_id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text("ไม่พบข้อมูลทริป"));
          }

          var tripData = snapshot.data!.data() as Map<String, dynamic>;
          int daysCount = tripData["daysCount"] ?? 0;
          DateTime startDate = (tripData['start_date'] as Timestamp).toDate();
          DateTime endDate = (tripData['end_date'] as Timestamp).toDate();
          String startDateStr = DateFormat('dd/MM/yyyy').format(startDate);
          String endDateStr = DateFormat('dd/MM/yyyy').format(endDate);

          return SingleChildScrollView(
            padding: EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[300],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(context, 1);
                  },
                  icon: Icon(Icons.search),
                  label: Text("ค้นหาสถานที่"),
                ),
                SizedBox(height: 20),
                _buildTripInfo(tripData, startDateStr, endDateStr),
                SizedBox(height: 20),
                ...List.generate(daysCount, (index) {
                  DateTime dayDate = startDate.add(Duration(days: index));
                  String day_id = DateFormat('dd-MM-yyyy').format(dayDate);
                  return _buildDayCard(index, dayDate, day_id);
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  // --------------------- TRIP INFO ---------------------
  Widget _buildTripInfo(Map<String, dynamic> tripData, String startDate, String endDate) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              "https://picsum.photos/seed/${tripData['name'] ?? 'trip'}/600/300",
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ชื่อทริป: ${tripData['name'] ?? 'ไม่มีชื่อ'}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: Colors.teal[700]),
                    SizedBox(width: 6),
                    Text("วันเริ่มต้น: $startDate", style: TextStyle(fontSize: 16)),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: Colors.teal[700]),
                    SizedBox(width: 6),
                    Text("วันสิ้นสุด: $endDate", style: TextStyle(fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------- DAY CARD ---------------------
  Widget _buildDayCard(int index, DateTime dayDate, String day_id) {
    final gradientColors = [
      Colors.orange[100],
      Colors.pink[50],
      Colors.blue[50],
      Colors.green[50],
      Colors.purple[50]
    ];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientColors[index % gradientColors.length]!, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(12),
        child: StreamBuilder<List<String>>(
          stream: DatabaseMethod().hasProvince(trip_id, day_id),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
            final province_chosen = snapshot.data!;
            final remaining = allProvinces.where((p) => !province_chosen.contains(p)).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.teal[700]),
                    SizedBox(width: 6),
                    Text(
                      "วันที่ ${index + 1} (${DateFormat('dd MMM yyyy').format(dayDate)})",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal[800]),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: province_chosen
                      .map((province) => Chip(
                            label: Text(province),
                            backgroundColor: Colors.teal[200],
                            onDeleted: () async {
                              final updated = [...province_chosen]..remove(province);
                              await DatabaseMethod().updateProvinceInDay(trip_id, day_id, updated);
                            },
                          ))
                      .toList(),
                ),
                SizedBox(height: 8),
                DropdownButton<String>(
                  value: null,
                  hint: Text('เลือกจังหวัด', style: TextStyle(color: Colors.teal[700])),
                  items: remaining
                      .map((value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    final updated = [...province_chosen, value];
                    await DatabaseMethod().updateProvinceInDay(trip_id, day_id, updated);
                  },
                ),
                Divider(color: Colors.grey[400], height: 20),
                Text("กิจกรรม / ที่พัก",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                StreamBuilder<QuerySnapshot>(
                  stream: DatabaseMethod().getPlacesinDay(trip_id, day_id),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                    var places = snapshot.data!.docs;
                    if (places.isEmpty) return Text("ยังไม่มีกิจกรรม");
                    return Column(
                      children: places.map((doc) {
                        var place = doc.data() as Map<String, dynamic>;
                        String timeText = "ยังไม่ระบุเวลา";
                        if (place['time'] != null) {
                          final DateTime dt = (place['time'] as Timestamp).toDate();
                          timeText = DateFormat('HH:mm').format(dt);
                        }
                        return Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          margin: EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: Image.network(
                              'https://picsum.photos/200/300',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                            title: Text(place['name'] ?? "ไม่มีชื่อ"),
                            subtitle: Text("เวลา: $timeText"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.access_time, color: Colors.teal[700]),
                                  onPressed: () async {
                                    final TimeOfDay? timeOfDay = await showTimePicker(
                                      context: context,
                                      initialTime: selectedTime,
                                      initialEntryMode: TimePickerEntryMode.dial,
                                      builder: (context, child) {
                                        return MediaQuery(
                                          data: MediaQuery.of(context).copyWith(
                                            alwaysUse24HourFormat: true,
                                          ),
                                          child: child ?? Container(),
                                        );
                                      },
                                    );
                                    if (timeOfDay != null) {
                                      setState(() {
                                        selectedTime = timeOfDay;
                                      });
                                      await DatabaseMethod().updateTimeActivities(
                                        trip_id,
                                        day_id,
                                        doc.id,
                                        timeOfDay,
                                      );
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => doc.reference.delete(),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.teal[700]),
                    onPressed: () => _addPlaceDialog(context, trip_id, day_id),
                    icon: Icon(Icons.add),
                    label: Text("เพิ่มสถานที่"),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // --------------------- ADD PLACE DIALOG ---------------------
  Future<void> _addPlaceDialog(BuildContext context, String? trip_id, String day_id) async {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: DefaultTabController(
          length: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TabBar(
                tabs: [
                  Tab(text: "สถานที่ทั้งหมด"),
                  Tab(text: "สถานที่แนะนำ"),
                  Tab(text: "รายการโปรด"),
                ],
              ),
              SizedBox(
                height: 300,
                child: TabBarView(
                  children: [
                    _buildAllPlacesTab(trip_id, day_id),
                    _buildRecommendedTab(trip_id, day_id),
                    _buildFavoriteTab(trip_id, day_id),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------- TAB 1: สถานที่ทั้งหมด ---------
  Widget _buildAllPlacesTab(String? trip_id, String day_id) {
    return StreamBuilder<QuerySnapshot>(
      stream: DatabaseMethod().getAllTouristAttraction(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
          return Center(child: Text("ไม่มีข้อมูล"));
        final data = snapshot.data!.docs;
        return ListView.builder(
          shrinkWrap: true,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final doc = data[index];
            final place_id = doc.id;
            final place_data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: Image.network(
                'https://picsum.photos/200/300',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
              title: Text(place_data['name'] ?? ''),
              subtitle: Text(place_data['province'] ?? ''),
              trailing: IconButton(
                onPressed: () async {
                  await DatabaseMethod().addPlace(
                    trip_id,
                    day_id,
                    place_id,
                    place_data["name"] ?? '',
                    place_data["location"] ?? GeoPoint(0, 0),
                  );
                  Fluttertoast.showToast(
                    msg: "เพิ่มสำเร็จ",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                },
                icon: Icon(Icons.add),
              ),
            );
          },
        );
      },
    );
  }

  // --------- TAB 2: สถานที่แนะนำ ---------
  Widget _buildRecommendedTab(String? trip_id, String day_id) {
    return StreamBuilder<QuerySnapshot>(
      stream: DatabaseMethod().getAllTouristAttraction(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
          return Center(child: Text("ไม่มีข้อมูล"));

        final scoringService = ScoringService();
        final List<Place> places = snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return Place(
            name: data['name'] ?? '',
            province: data['province'] ?? '',
            rating: (data['rating'] ?? 0).toDouble(),
            likes: data['likes'] ?? 0,
            distance: (data['distance'] ?? 0).toDouble(),
            placeTypes: List<String>.from(data['types'] ?? []),
          );
        }).toList();

        places.sort((a, b) {
          final scoreA = scoringService.calculatePlaceScore(place: a, userInterests: userInterests);
          final scoreB = scoringService.calculatePlaceScore(place: b, userInterests: userInterests);
          return scoreB.compareTo(scoreA);
        });

        final topPlaces = places.take(5).toList();

        return ListView.builder(
          shrinkWrap: true,
          itemCount: topPlaces.length,
          itemBuilder: (context, index) {
            final place = topPlaces[index];
            final level = scoringService.calculatePlaceScoreLevel(place: place, userInterests: userInterests);
            return ListTile(
              leading: Image.network(
                'https://picsum.photos/200/300',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
              title: Text(place.name),
              subtitle: Text("${place.province} | คะแนนระดับ: $level/5"),
              trailing: IconButton(
                onPressed: () async {
                  await DatabaseMethod().addPlace(
                    trip_id,
                    day_id,
                    place.name,
                    place.name,
                    GeoPoint(0, 0),
                  );
                  Fluttertoast.showToast(
                    msg: "เพิ่มสำเร็จ",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                },
                icon: Icon(Icons.add),
              ),
            );
          },
        );
      },
    );
  }

  // --------- TAB 3: รายการโปรด ---------
  Widget _buildFavoriteTab(String? trip_id, String day_id) {
    return StreamBuilder<QuerySnapshot>(
      stream: DatabaseMethod().getFavorite(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
          return Center(child: Text("ไม่มีข้อมูลรายการโปรด"));
        final data = snapshot.data!.docs;
        return ListView.builder(
          shrinkWrap: true,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final doc = data[index];
            final place_id = doc.id;
            final place_data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: Image.network(
                'https://picsum.photos/200/300',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
              title: Text(place_data['name'] ?? ''),
              subtitle: Text(place_data['province'] ?? ''),
              trailing: IconButton(
                onPressed: () async {
                  await DatabaseMethod().addPlace(
                    trip_id,
                    day_id,
                    place_id,
                    place_data["name"] ?? '',
                    place_data["location"] ?? GeoPoint(0, 0),
                  );
                  Fluttertoast.showToast(
                    msg: "เพิ่มจากรายการโปรดสำเร็จ",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                },
                icon: Icon(Icons.add),
              ),
            );
          },
        );
      },
    );
  }
}
