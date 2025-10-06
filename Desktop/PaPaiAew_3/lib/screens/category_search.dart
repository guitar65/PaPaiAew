import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'detail_screen.dart';
import '../service/database.dart';

class CategorySearchPage extends StatefulWidget {
  final String selectedCategory;

  const CategorySearchPage({super.key, required this.selectedCategory});

  @override
  State<CategorySearchPage> createState() => CategorySearchState();
}

class CategorySearchState extends State<CategorySearchPage> {
  late String selectedCategory;
  late QuerySnapshot _allResults; //*เก็บทุกค่าที่สามารถดึงมาได้จาก firebase
  String searchQuery = ""; // <-- Move searchQuery here

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'ค้นหาในหมวดหมู่$selectedCategory',
          style: TextStyle(color: Color(0xffffffff)),
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "ค้นหาสถานที่...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),

            StreamBuilder(
              stream: DatabaseMethod().getAttractionsByType(selectedCategory),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }

                _allResults = snapshot.data!;

                print("searchQuery: $searchQuery");

                final filteredPlaces =
                    searchQuery.isEmpty
                        ? _allResults
                            .docs // ถ้า searchQuery ว่าง → แสดงทั้งหมด
                        : _allResults.docs.where((place) {
                          final name = place['name'].toString().toLowerCase();
                          final province =
                              place['province'].toString().toLowerCase();
                          final type = List<String>.from(place['type']);
                          return name.contains(searchQuery) ||
                              province.contains(searchQuery) ||
                              type.any(
                                (t) => t.toLowerCase().contains(searchQuery),
                              );
                        }).toList();

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPlaces.length,
                  itemBuilder: (context, index) {
                    final place = filteredPlaces[index];
                    final placeId = place.id;

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => DetailPage(selectedItem: place),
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
                                  place['images'][0],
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
                                              place["name"],
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              overflow:
                                                  TextOverflow
                                                      .ellipsis, // ตัดด้วย ...
                                              maxLines: 1, // จำกัด 1 บรรทัด
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          StreamBuilder(
                                            stream: DatabaseMethod().isFavorite(
                                              placeId,
                                            ),
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return Icon(
                                                  Icons.favorite_border,
                                                );
                                              }
                                              final isFavorite =
                                                  snapshot.data ?? false;
                                
                                              return Icon(
                                                isFavorite
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color:
                                                    isFavorite
                                                        ? Colors.red
                                                        : Colors.grey,
                                                size: 18,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                
                                      Text(place["province"]),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            size: 12,
                                            color: Colors.orange,
                                          ),
                                          Text("${place['rating']}"),
                                
                                          const SizedBox(width: 10),
                                
                                          const Icon(
                                            Icons.favorite,
                                            size: 12,
                                            color: Colors.redAccent,
                                          ),
                                          Text("${place['likes']}"),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Wrap(
                                            spacing:
                                                8.0, // ระยะห่างแนวนอนระหว่างแต่ละ Chip
                                            runSpacing:
                                                4.0, // ระยะห่างแนวตั้งเมื่อขึ้นบรรทัดใหม่
                                            children:
                                                (place['type']
                                                        is List) // ? ตรวจสอบว่าเป็น List หรือไม่
                                                    ? (place['type']
                                                            as List) // ? ถ้าเป็น List ให้ Cast เป็น List (dynamic)
                                                        .map((dynamic type) {
                                                          // วนลูปแต่ละ element โดยที่ type เป็น dynamic
                                                          if (type is String) {
                                                            // ? ตรวจสอบว่าแต่ละ element เป็น String หรือไม่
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
                                                                color:
                                                                    Colors
                                                                        .blue
                                                                        .shade700,
                                                                fontSize: 10,
                                                              ),
                                                              padding:
                                                                  EdgeInsets.symmetric(
                                                                    horizontal: 6,
                                                                    vertical: 2,
                                                                  ),
                                                              materialTapTargetSize:
                                                                  MaterialTapTargetSize
                                                                      .shrinkWrap,
                                                            );
                                                          }
                                                          return const SizedBox.shrink(); // ? ถ้าไม่ใช่ String ให้คืน Widget เปล่า
                                                        })
                                                        .toList()
                                                    : [], // ? ถ้า data['type'] ไม่ใช่ List ให้คืน List เปล่า
                                          ),
                                        ],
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
          ],
        ),
      ),
    );
  }
}
