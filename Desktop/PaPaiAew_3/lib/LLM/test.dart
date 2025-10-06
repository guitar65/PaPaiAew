// import 'package:firebase_ai/firebase_ai.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'dart:io';
// import 'package:path_provider/path_provider.dart';


// /// [promptText]: ข้อความ Prompt หลักที่จะส่งไปยัง Gemini API (บทบาท)
// /// [detailsMap]: Map ที่มีรายละเอียดเพิ่มเติม (เช่น จังหวัด, จำนวนวัน, ความสนใจ)

// final promptText = """
// คุณคือนักวางแผนการท่องเที่ยว 
// มีหน้าที่จัดแผนการเดินทางในแต่ละวันให้กับผู้ใช้
// โดยแสดงผลเป็นแผนรายวัน เช่น
// - วันที่ 1: ... เช้า / บ่าย / เย็น
// - วันที่ 2: ...
// กรุณาให้คำตอบอย่างละเอียดในรูปแบบข้อความหลายบรรทัด
// คุณมีหน้าที่เลือกสถานที่ให้กับผู้ใช้
// ไม่ต้องทักทายและทวน prompt
// """;

// const Map<String, String?> detailsMap = {
//   "จังหวัด": "เชียงใหม่",
//   "จำนวนวัน": "3 วัน 2 คืน",
//   "ความสนใจ": "ธรรมชาติ, ถนนคนเดิน",
//   "รายละเอียดอื่น ๆ": "มีสัตว์เลี้ยงไปด้วย",
// };

// Future<String?> generateTextWithGemini() async {
//   try {
//     final model = FirebaseAI.googleAI().generativeModel(
//       model: 'gemini-2.5-flash',
//       generationConfig: GenerationConfig(
//         maxOutputTokens: 6000, // เพิ่มขนาดผลลัพธ์
//         temperature: 0.7, // ปรับความสร้างสรรค์
//         topP: 1,
//         topK: 40,
//       ),
//     );

//     String detailsString = detailsMap.entries
//         .map((entry) => "${entry.key}: ${entry.value ?? 'ไม่ระบุ'}")
//         .join('\n');

//     final fullPrompt = "$promptText\n\nข้อมูลที่มีอยู่:\n$detailsString";

//     final promptContent = [Content.text(fullPrompt)];

//     final response = await model.generateContent(promptContent);
//     return response.text;
//   } catch (e) {
//     print("เกิดข้อผิดพลาดในการสร้างข้อความด้วย Gemini: $e");
//     return null;
//   }
// }

// Future<void> saveGeminiOutput(String content) async {
//   final directory = await getApplicationDocumentsDirectory(); // ✅ ได้ path ที่อนุญาตเขียนไฟล์
//   final filePath = '${directory.path}/gemini_output.txt';
//   final file = File(filePath);

//   await file.writeAsString(content);

//   print('✅ บันทึกผลลัพธ์ไว้ที่: $filePath');
// }