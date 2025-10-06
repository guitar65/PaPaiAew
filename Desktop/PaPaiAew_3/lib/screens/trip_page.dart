import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_place_page.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key});

  // ✅ stream สำหรับนับจำนวนสถานที่ในทริป
  Stream<int> getPlaceCountStream(String tripId) {
    return FirebaseFirestore.instance
        .collection('trips')
        .doc(tripId)
        .collection('places')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("แผนการเดินทาง")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('trips').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final trips = snapshot.data!.docs;

          if (trips.isEmpty) {
            return const Center(child: Text("ยังไม่มีทริป"));
          }

          return ListView.builder(
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];
              final tripId = trip.id;
              final tripName = trip['name'] ?? "ไม่มีชื่อทริป";
              final startDate = trip['startDate'] ?? "-";
              final endDate = trip['endDate'] ?? "-";
              final imageUrl = trip['imageUrl'] ??
                  "https://picsum.photos/400/200"; // fallback กัน null

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(imageUrl,
                          height: 180, width: double.infinity, fit: BoxFit.cover),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tripName,
                              style: Theme.of(context).textTheme.titleLarge),
                          Text("วันที่: เริ่ม $startDate - สิ้นสุด $endDate"),
                          const SizedBox(height: 8),

                          // ✅ เช็คจำนวนสถานที่แบบเรียลไทม์
                          StreamBuilder<int>(
                            stream: getPlaceCountStream(tripId),
                            builder: (context, placeSnapshot) {
                              if (!placeSnapshot.hasData) {
                                return const Text("กำลังโหลด...");
                              }
                              final count = placeSnapshot.data!;
                              if (count == 0) {
                                return const Text(
                                  "ไม่มีสถานที่ในทริปนี้",
                                  style: TextStyle(color: Colors.grey),
                                );
                              } else {
                                return Text(
                                  "มี $count สถานที่ในทริปนี้",
                                  style: const TextStyle(color: Colors.green),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddPlacePage(tripId: tripId),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: const Text("เพิ่มสถานที่"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
