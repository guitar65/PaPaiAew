import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddPlacePage extends StatefulWidget {
  final String tripId;

  const AddPlacePage({super.key, required this.tripId});

  @override
  State<AddPlacePage> createState() => _AddPlacePageState();
}

class _AddPlacePageState extends State<AddPlacePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  Future<void> _savePlace() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(widget.tripId)
          .collection('places')
          .add({
        'name': _nameController.text,
        'description': _descController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _descController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final placesRef = FirebaseFirestore.instance
        .collection('trips')
        .doc(widget.tripId)
        .collection('places')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มและดูสถานที่")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ฟอร์มเพิ่มสถานที่
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: "ชื่อสถานที่"),
                    validator: (value) =>
                        value == null || value.isEmpty ? "กรุณากรอกชื่อ" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: "รายละเอียด"),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _savePlace,
                    icon: const Icon(Icons.save),
                    label: const Text("บันทึก"),
                  ),
                  const Divider(height: 32),
                ],
              ),
            ),

            // แสดงข้อมูลเรียลไทม์
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: placesRef.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text("เกิดข้อผิดพลาด"));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final places = snapshot.data!.docs;

                  if (places.isEmpty) {
                    return const Center(child: Text("ยังไม่มีสถานที่ในทริปนี้"));
                  }

                  return ListView.builder(
                    itemCount: places.length,
                    itemBuilder: (context, index) {
                      final place = places[index];
                      return ListTile(
                        leading: const Icon(Icons.place, color: Colors.blue),
                        title: Text(place['name'] ?? 'ไม่มีชื่อ'),
                        subtitle: Text(place['description'] ?? ''),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
