import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'detail_screen.dart';
import '../service/database.dart';

class UserFavoritePage extends StatefulWidget {
  const UserFavoritePage({super.key});

  @override
  State<UserFavoritePage> createState() => UserFavoriteState();
}

class UserFavoriteState extends State<UserFavoritePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'รายการที่คุณชื่นชอบ',
          style: TextStyle(color: Color(0xffffffff)),
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: DatabaseMethod().getFavorite(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text("ยังไม่มีรายการที่ถูกใจ"),
                    ),
                  );
                }

                final favs = snapshot.data!.docs;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: favs.length,
                  itemBuilder: (context, index) {
                    final place = favs[index];
                    final placeId = place.id;

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('tourist_attractions')
                          .where(FieldPath.documentId, isEqualTo: placeId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SizedBox.shrink();
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final placeDoc = snapshot.data!.docs.first.data()
                            as Map<String, dynamic>?;

                        if (placeDoc == null) {
                          return const SizedBox.shrink();
                        }

                        final name = placeDoc["name"] ?? "ไม่ทราบชื่อ";
                        final province = placeDoc["province"] ?? "-";
                        final rating = placeDoc["rating"] ?? 0.0;
                        final likes = placeDoc["likes"] ?? 0;
                        final types = placeDoc["type"] is List
                            ? List<String>.from(placeDoc["type"])
                            : <String>[];

                        final images = placeDoc["images"] is List &&
                                placeDoc["images"].isNotEmpty
                            ? placeDoc["images"][0]
                            : "https://via.placeholder.com/120"; // fallback รูป default

                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetailPage(
                                  selectedItem:
                                      snapshot.data!.docs.first, // ส่ง doc ไป
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 110),
                              width: double.infinity,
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
                                      images,
                                      height: 120,
                                      width: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              StreamBuilder<bool>(
                                                stream: DatabaseMethod()
                                                    .isFavorite(placeId),
                                                builder: (context, favSnap) {
                                                  if (favSnap.connectionState ==
                                                      ConnectionState.waiting) {
                                                    return const Icon(
                                                      Icons.favorite_border,
                                                    );
                                                  }
                                                  final isFavorite =
                                                      favSnap.data ?? false;

                                                  return Icon(
                                                    isFavorite
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    color: isFavorite
                                                        ? Colors.red
                                                        : Colors.grey,
                                                    size: 18,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                          Text(province),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 12,
                                                color: Colors.orange,
                                              ),
                                              Text("$rating"),
                                              const SizedBox(width: 10),
                                              const Icon(
                                                Icons.favorite,
                                                size: 12,
                                                color: Colors.redAccent,
                                              ),
                                              Text("$likes"),
                                            ],
                                          ),
                                          Wrap(
                                            spacing: 8.0,
                                            runSpacing: 4.0,
                                            children: types.map((type) {
                                              return Chip(
                                                label: Text(type),
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                  255,
                                                  243,
                                                  249,
                                                  255,
                                                ),
                                                labelStyle: TextStyle(
                                                  color: Colors.blue.shade700,
                                                  fontSize: 10,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                materialTapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
