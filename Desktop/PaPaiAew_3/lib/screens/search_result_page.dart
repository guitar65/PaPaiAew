import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'detail_screen.dart';
import '../service/database.dart';

class SearchResultPage extends StatelessWidget {
  final String keyword;
  final String? category;
  final String? province;

  const SearchResultPage({
    super.key,
    required this.keyword,
    this.category,
    this.province,
  });

  // ประกาศ list คงที่แบบ static const
  static const List<String> provinces = [
    "เชียงใหม่",
    "เชียงราย",
    "ลำปาง",
    "ลำพูน",
    "แม่ฮ่องสอน"
  ];

  static const List<String> categories = [
    "ที่พัก",
    "โรงแรม",
    "ร้านอาหาร",
    "ร้านกาแฟ",
    "ประวัติศาสตร์",
    "ธรรมชาติ",
    "แหล่งช้อปปิ้ง",
  ];

  // ฟังก์ชัน parse keyword
  Map<String, String?> parseKeyword(String input) {
    final parts = input.toLowerCase().trim().split(RegExp(r'\s+'));
    String? foundCategory;
    String? foundProvince;

    for (var part in parts) {
      if (categories.any((cat) => cat.toLowerCase() == part)) {
        foundCategory =
            categories.firstWhere((cat) => cat.toLowerCase() == part);
      }
      if (provinces.any((prov) => prov.toLowerCase() == part)) {
        foundProvince =
            provinces.firstWhere((prov) => prov.toLowerCase() == part);
      }
    }
    return {
      "category": foundCategory,
      "province": foundProvince,
    };
  }

  // ฟังก์ชัน toggle favorite
  Future<void> toggleFavorite(String placeId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final favDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(placeId);

    final snapshot = await favDoc.get();

    if (snapshot.exists) {
      await favDoc.delete();
    } else {
      await favDoc.set({
        'placeId': placeId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  // Stream ตรวจสอบ favorite
  Stream<bool> isFavoriteStream(String placeId) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(false);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(placeId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parseKeyword(keyword);
    final searchCategory = category ?? parsed["category"];
    final searchProvince = province ?? parsed["province"];

    Stream<QuerySnapshot> searchStream;

    if (searchCategory != null || searchProvince != null) {
      searchStream = DatabaseMethod().searchByTypeAndProvince(
        searchCategory,
        searchProvince,
      );
    } else {
      searchStream = DatabaseMethod().searchPlacesByName(keyword);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("ผลลัพธ์สำหรับ '$keyword'"),
        backgroundColor: const Color(0xff49326b),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: searchStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("เกิดข้อผิดพลาด: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("ไม่พบสถานที่ที่ค้นหา"));
          }

          final places = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: places.length,
            itemBuilder: (context, index) {
              final placeDoc = places[index];
              final placeId = placeDoc.id;
              final data = placeDoc.data() as Map<String, dynamic>;

              final imageUrl = (data["images"] != null &&
                      (data["images"] as List).isNotEmpty)
                  ? data["images"][0]
                  : "https://via.placeholder.com/120";

              final name = data["name"] ?? "ไม่มีชื่อ";
              final province = data["province"] ?? "-";
              final rating = (data["rating"] ?? 0).toDouble();
              final likes = data["likes"] ?? 0;
              final types = List<String>.from(data["type"] ?? []);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPage(selectedItem: placeDoc),
                      ),
                    );
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 110),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                            bottom: Radius.circular(16),
                          ),
                          child: Image.network(
                            imageUrl,
                            height: 120,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    StreamBuilder<bool>(
                                      stream: isFavoriteStream(placeId),
                                      builder: (context, favSnapshot) {
                                        final isFav = favSnapshot.data ?? false;
                                        return InkWell(
                                          onTap: () => toggleFavorite(placeId),
                                          child: Icon(
                                            isFav
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: isFav ? Colors.red : Colors.grey,
                                            size: 18,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                Text(province),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 12, color: Colors.orange),
                                    const SizedBox(width: 2),
                                    Text(rating.toStringAsFixed(1)),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.favorite, size: 12, color: Colors.redAccent),
                                    const SizedBox(width: 2),
                                    Text(likes.toString()),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6.0,
                                  runSpacing: 4.0,
                                  children: types.map((type) {
                                    return Chip(
                                      label: Text(type),
                                      backgroundColor: const Color.fromARGB(255, 243, 249, 255),
                                      labelStyle: TextStyle(
                                        color: Colors.blue.shade700,
                                        fontSize: 10,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
