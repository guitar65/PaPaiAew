import 'package:flutter/material.dart';
import 'package:myapp/screens/search_result_page.dart';
import 'package:myapp/screens/category_search.dart';
import 'package:myapp/screens/detail_screen.dart';
import 'package:myapp/service/database.dart';

const kHomeTopic = TextStyle(fontSize: 20, fontWeight: FontWeight.normal);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final TextEditingController searchController = TextEditingController();

  final List<String> listCategory = [
    "ที่พัก",
    "ร้านอาหาร",
    "ร้านกาแฟ",
    "ประวัติศาสตร์",
    "ธรรมชาติ",
    "แหล่งช้อปปิ้ง",
  ];

  final List<IconData> listCatIcon = [
    Icons.hotel,
    Icons.fastfood_sharp,
    Icons.coffee,
    Icons.temple_buddhist,
    Icons.nature,
    Icons.shopping_bag,
  ];

  final List<String> provinces = [
    "เชียงใหม่",
    "เชียงราย",
    "ลำปาง",
    "ลำพูน",
    "แม่ฮ่องสอน",
  ];

  void _searchPlace(String keyword) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    String? matchedCategory;
    String? matchedProvince;

    for (var cat in listCategory) {
      if (trimmed.contains(cat)) {
        matchedCategory = cat;
        break;
      }
    }

    for (var prov in provinces) {
      if (trimmed.contains(prov)) {
        matchedProvince = prov;
        break;
      }
    }

    if (matchedCategory != null && matchedProvince == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategorySearchPage(selectedCategory: matchedCategory!),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchResultPage(
            keyword: trimmed,
            category: matchedCategory,
            province: matchedProvince,
          ),
        ),
      );
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: kHomeTopic),
      ),
    );
  }

  Widget _buildPopularList(String type) {
    return SizedBox(
      height: 250,
      child: StreamBuilder(
        stream: DatabaseMethod().getMostPopular(type),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("เกิดข้อผิดพลาด: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("ไม่มีข้อมูล"));
          }

          final places = snapshot.data!.docs;

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index].data() as Map<String, dynamic>;

              final imageUrl = (place['images'] != null && place['images'].isNotEmpty)
                  ? place['images'][0]
                  : 'https://via.placeholder.com/150';

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(selectedItem: places[index]),
                    ),
                  );
                },
                child: Container(
                  width: 160,
                  margin: EdgeInsets.only(left: index == 0 ? 16 : 8, right: 8, bottom: 10),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                          imageUrl,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 120,
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          place['name'] ?? "ไม่มีชื่อสถานที่",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          place['province'] ?? "-",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              type == "rating" ? Icons.star : Icons.favorite,
                              size: 16,
                              color: type == "rating" ? Colors.orange : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text("${place[type] ?? '0'}"),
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
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banner + Search Bar
              Stack(
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage("https://picsum.photos/id/1003/800/400"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 16,
                    right: 16,
                    child: Column(
                      children: [
                        const Text(
                          'Where do you want to go?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            shadows: [Shadow(blurRadius: 10, color: Colors.black, offset: Offset(3, 3))],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: searchController,
                                  decoration: const InputDecoration(
                                    hintText: 'Explore now',
                                    border: InputBorder.none,
                                  ),
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (value) => _searchPlace(value),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _searchPlace(searchController.text),
                                child: const Icon(Icons.search, color: Colors.deepPurple),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Categories Horizontal Scroll
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: listCategory.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 16 : 8,
                        right: index == listCategory.length - 1 ? 16 : 8,
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _searchPlace(listCategory[index]),
                            borderRadius: BorderRadius.circular(50),
                            child: CircleAvatar(
                              backgroundColor: const Color(0xff49326b),
                              radius: 28,
                              child: Icon(listCatIcon[index], color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(listCategory[index], style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
              ),

              sectionTitle("ได้รับคะแนนรีวิวสูงบน Google Maps"),
              _buildPopularList("rating"),

              sectionTitle("ถูกเพิ่มเป็นรายการโปรดมากที่สุด"),
              _buildPopularList("likes"),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
