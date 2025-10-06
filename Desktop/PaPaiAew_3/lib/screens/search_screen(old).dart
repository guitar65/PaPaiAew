import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'detail_screen.dart';
import 'filter_screen.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => SearchPageState();
}

class SearchPageState extends State<SearchPage> {
  // เก็บข้อมูลจาก Firebase (DocumentSnapshot ทั้งหมด)
  List<DocumentSnapshot> _allResults = [];

  // เก็บผลลัพธ์หลังการค้นหา/กรอง (DocumentSnapshot)
  List<DocumentSnapshot> _resultList = [];

  final TextEditingController _searchController = TextEditingController();

  // เก็บผลจาก filter (เก็บเป็น lowercase เพื่อเปรียบเทียบได้ง่าย)
  List<String> _currentSelectedProvinces = [];
  List<String> _currentlyTypeSelected = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // เรียกดึงข้อมูลเริ่มต้น
    getClientStream();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // listener ของ search field
  void _onSearchChanged() {
    searchResultList();
  }

  // เปิดหน้า filter แล้วรับผลกลับมา (คาดว่า FilterPage คืน Map<String, List<String>>)
  Future<void> _openFilterPage() async {
    final Map<String, List<String>>? filterResults =
        await Navigator.push<Map<String, List<String>>>(
      context,
      MaterialPageRoute(builder: (context) => FilterPage()),
    );

    if (filterResults != null) {
      setState(() {
        // เก็บเป็น lowercase เพื่อให้การเปรียบเทียบเสถียร
        _currentSelectedProvinces = (filterResults['provinces'] ?? [])
            .map((e) => e.toString().toLowerCase())
            .toList();
        _currentlyTypeSelected = (filterResults['types'] ?? [])
            .map((e) => e.toString().toLowerCase())
            .toList();
      });
      searchResultList();
    }
  }

  void _resetFiltersAndSearch() {
    setState(() {
      _searchController.clear();
      _currentSelectedProvinces = [];
      _currentlyTypeSelected = [];
    });
    searchResultList();
  }

  // ฟังก์ชันหลักการค้นหา + กรอง
  void searchResultList() {
    final searchWord = _searchController.text.trim().toLowerCase();

    List<DocumentSnapshot> filteredList = [];

    if (searchWord.isNotEmpty ||
        _currentSelectedProvinces.isNotEmpty ||
        _currentlyTypeSelected.isNotEmpty) {
      filteredList = _allResults.where((docSnap) {
        final data = docSnap.data() as Map<String, dynamic>?;

        if (data == null) return false;

        // --- prepare types (รองรับ String หรือ List)
        List<String> itemTypes = [];
        final rawTypeValue = data['type'];
        if (rawTypeValue is String) {
          itemTypes = [rawTypeValue.toLowerCase()];
        } else if (rawTypeValue is List) {
          itemTypes = rawTypeValue
              .whereType<String>()
              .map((e) => e.toLowerCase())
              .toList();
        }

        // --- province
        final String itemProvince =
            (data['province']?.toString() ?? '').toLowerCase();

        // --- name
        final String itemName = (data['name']?.toString() ?? '').toLowerCase();

        // matchesSearch
        bool matchesSearch = true;
        if (searchWord.isNotEmpty) {
          matchesSearch = itemName.contains(searchWord);
        }

        // matchesProvince
        bool matchesProvince = true;
        if (_currentSelectedProvinces.isNotEmpty) {
          matchesProvince =
              _currentSelectedProvinces.contains(itemProvince);
        }

        // matchesType
        bool matchesType = true;
        if (_currentlyTypeSelected.isNotEmpty) {
          // ถ้ามีประเภทใน itemTypes ที่ตรงกับ selected types ก็ถือว่า match
          matchesType = itemTypes.any((t) => _currentlyTypeSelected.contains(t));
        }

        return matchesSearch && matchesProvince && matchesType;
      }).toList();
    } else {
      // ไม่มีกรองและไม่ค้นหา => แสดงทั้งหมด
      filteredList = List.from(_allResults);
    }

    setState(() {
      _resultList = filteredList;
    });
  }

  // ดึงข้อมูลทั้งหมดจาก Firebase (ครั้งเดียว)
  Future<void> getClientStream() async {
    try {
      final data = await FirebaseFirestore.instance
          .collection('tourist_attractions')
          .orderBy('name')
          .get();

      setState(() {
        _allResults = data.docs;
      });

      // อัปเดตผลลัพธ์เริ่มต้น
      searchResultList();
    } catch (e) {
      // ถ้าต้องการ สามารถแสดง error UI ได้
      debugPrint('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool noResults = _resultList.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(controller: _searchController),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _openFilterPage,
                  icon: const Icon(Icons.filter_list_alt),
                  label: const Text('Filter'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    // ตัวอย่าง: ยังไม่มี sorting logic — สามารถเพิ่มได้ตามต้องการ
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sort: ยังไม่เปิดใช้งาน')),
                    );
                  },
                  icon: const Icon(Icons.sort),
                  label: const Text('Sort'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _resetFiltersAndSearch,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ผลลัพธ์การค้นหา
          Expanded(
            child: noResults
                ? const Center(child: Text('no results found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _resultList.length,
                    itemBuilder: (context, index) {
                      final doc = _resultList[index];
                      final data = doc.data() as Map<String, dynamic>?;

                      if (data == null) return const SizedBox.shrink();

                      // ป้องกันกรณีไม่มี images หรือรูปว่าง
                      String imageUrl = 'https://picsum.photos/200/300';
                      if (data['images'] is List && (data['images'] as List).isNotEmpty) {
                        final first = (data['images'] as List).first;
                        if (first is String && first.isNotEmpty) imageUrl = first;
                      }

                      final name = data['name']?.toString() ?? 'ไม่มีชื่อ';
                      final province = data['province']?.toString() ?? '';

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(imageUrl, width: 56, height: 56, fit: BoxFit.cover),
                        ),
                        title: Text(name),
                        subtitle: Text(province),
                        onTap: () {
                          // ส่ง DocumentSnapshot ไปยัง DetailPage (หรือปรับตาม signature ของคุณ)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailPage(selectedItem: doc),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
