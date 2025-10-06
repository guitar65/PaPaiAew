import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SetInterestPage extends StatefulWidget {
  const SetInterestPage({super.key});

  @override
  State<SetInterestPage> createState() => SetInterestPageState();
}

class SetInterestPageState extends State<SetInterestPage> {
  final String? uid = FirebaseAuth.instance.currentUser?.uid;
  List<String> selectedInterests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInterests();
  }

  Future<void> _loadUserInterests() async {
    if (uid == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();
      if (doc.exists && doc.data() != null) {
        setState(() {
          selectedInterests = List<String>.from(doc.data()!["interests"] ?? []);
        });
      }
    } catch (e) {
      debugPrint("Error loading interests: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> toggleFavorite(String placeId) async {
    if (uid == null) return;
    final userDoc = FirebaseFirestore.instance.collection("users").doc(uid);

    final doc = await userDoc.get();
    List<String> favorites = [];
    if (doc.exists && doc.data()!.containsKey("favorites")) {
      favorites = List<String>.from(doc.data()!["favorites"]);
    }

    if (favorites.contains(placeId)) {
      favorites.remove(placeId);
    } else {
      favorites.add(placeId);
    }

    await userDoc.set({"favorites": favorites}, SetOptions(merge: true));
  }

  bool isFavorite(String placeId, List<String> favorites) {
    return favorites.contains(placeId);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("ตั้งค่าความสนใจ"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("places").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("ไม่มีข้อมูลสถานที่"));
          }

          final places = snapshot.data!.docs;

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection("users").doc(uid).get(),
            builder: (context, userSnapshot) {
              List<String> favorites = [];
              if (userSnapshot.hasData &&
                  userSnapshot.data != null &&
                  userSnapshot.data!.exists &&
                  userSnapshot.data!.data() != null) {
                final data = userSnapshot.data!.data() as Map<String, dynamic>;
                favorites = List<String>.from(data["favorites"] ?? []);
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: places.length,
                itemBuilder: (context, index) {
                  final place = places[index].data() as Map<String, dynamic>;
                  final placeId = places[index].id;

                  final imageUrl = (place["images"] != null &&
                          place["images"].isNotEmpty)
                      ? place["images"][0]
                      : "https://via.placeholder.com/400x200";

                  final name = place["name"] ?? "ไม่มีชื่อ";
                  final province = place["province"] ?? "-";
                  final rating = place["rating"]?.toDouble() ?? 0.0;
                  final likes = place["likes"] ?? 0;
                  final categories = List<String>.from(place["categories"] ?? []);

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 6,
                    margin: const EdgeInsets.only(bottom: 20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        // 👉 Navigator.push ไปหน้า DetailPage ได้
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // รูปภาพ
                          Stack(
                            children: [
                              Hero(
                                tag: placeId,
                                child: Image.network(
                                  imageUrl,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: InkWell(
                                  onTap: () => toggleFavorite(placeId),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(scale: anim, child: child),
                                    child: Icon(
                                      isFavorite(placeId, favorites)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      key: ValueKey<bool>(isFavorite(placeId, favorites)),
                                      color: Colors.redAccent,
                                      size: 28,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // เนื้อหา
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  province,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.star,
                                        size: 18, color: Colors.orange),
                                    const SizedBox(width: 4),
                                    Text(rating.toStringAsFixed(1)),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.favorite,
                                        size: 18, color: Colors.red),
                                    const SizedBox(width: 4),
                                    Text(likes.toString()),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: -8,
                                  children: categories.map((cat) {
                                    return Chip(
                                      label: Text(cat),
                                      backgroundColor: Colors.deepPurple.shade50,
                                      labelStyle: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    );
                                  }).toList(),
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
        },
      ),
    );
  }
}
