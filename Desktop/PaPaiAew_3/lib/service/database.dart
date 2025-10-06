import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Database {
  Future<Map<String, dynamic>?> getData({required String path}) async {
    final reference = FirebaseFirestore.instance.doc(path);
    try {
      final docSnapshot = await reference.get();
      if (docSnapshot.exists) {
        return docSnapshot.data();
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("Error in getData: $e");
      return null;
    }
  }
}

class DatabaseMethod {
  String? get userId => FirebaseAuth.instance.currentUser?.uid;

  // ----------------- Popular -----------------
  Stream<QuerySnapshot> getMostPopular(String mostOf) {
    return FirebaseFirestore.instance
        .collection("tourist_attractions")
        .orderBy(mostOf, descending: true)
        .limit(6)
        .snapshots();
  }

  // ----------------- Category Search -----------------
  Stream<QuerySnapshot> getAttractionsByType(String category) {
    return FirebaseFirestore.instance
        .collection('tourist_attractions')
        .where('type', arrayContains: category)
        .snapshots();
  }

  // ----------------- Smart Search -----------------
  Stream<QuerySnapshot> searchByTypeAndProvince(String? category, String? province) {
    Query query = FirebaseFirestore.instance.collection('tourist_attractions');

    if (category != null && category.trim().isNotEmpty) {
      query = query.where('type', arrayContains: category);
    }

    if (province != null && province.trim().isNotEmpty) {
      query = query.where('province', isEqualTo: province);
    }

    if ((category == null || category.trim().isEmpty) &&
        (province == null || province.trim().isEmpty)) {
      query = query.orderBy('name');
    }

    return query.snapshots();
  }

  Map<String, String?> parseKeywordForSearch(String keyword) {
    final categories = [
      "ที่พัก",
      "โรงแรม",
      "ร้านอาหาร",
      "ร้านกาแฟ",
      "ประวัติศาสตร์",
      "ธรรมชาติ",
      "แหล่งช้อปปิ้ง",
    ];

    final provinces = [
      "เชียงใหม่",
      "เชียงราย",
      "ลำปาง",
      "ลำพูน",
      "แม่ฮ่องสอน",
    ];

    String? foundCategory;
    String? foundProvince;
    final lowerKeyword = keyword.toLowerCase();

    for (var cat in categories) {
      if (lowerKeyword.contains(cat.toLowerCase())) {
        foundCategory = cat;
        break;
      }
    }

    for (var prov in provinces) {
      if (lowerKeyword.contains(prov.toLowerCase())) {
        foundProvince = prov;
        break;
      }
    }

    return {"category": foundCategory, "province": foundProvince};
  }

  Stream<QuerySnapshot> searchAttractionsSmart(String keyword) {
    final parsed = parseKeywordForSearch(keyword);
    final cat = parsed["category"];
    final prov = parsed["province"];

    if (cat != null || prov != null) {
      return searchByTypeAndProvince(cat, prov);
    }

    return searchPlacesByName(keyword);
  }

  Stream<QuerySnapshot> searchPlacesByName(String keyword) {
    return FirebaseFirestore.instance
        .collection('tourist_attractions')
        .orderBy('name')
        .startAt([keyword])
        .endAt([keyword + '\uf8ff'])
        .snapshots();
  }

  // ----------------- CRUD Trips -----------------
  Future<void> createNewTrip(Map<String, dynamic> basicTripInfo) async {
    try {
      int daysCount = basicTripInfo["end_date"]
              .difference(basicTripInfo["start_date"])
              .inDays +
          1;

      DocumentReference tripRef = await FirebaseFirestore.instance
          .collection("trips")
          .add({
        ...basicTripInfo,
        "daysCount": daysCount,
        "createdAt": FieldValue.serverTimestamp(),
        "userId": userId,
      });

      for (int i = 0; i < daysCount; i++) {
        DateTime dayDate = basicTripInfo["start_date"].add(Duration(days: i));
        String dayId = "${dayDate.day}-${dayDate.month}-${dayDate.year}";
        await tripRef.collection("trip_activities").doc(dayId).set({
          "date": dayDate,
        });
      }
    } catch (e) {
      debugPrint("Error in createNewTrip: $e");
      rethrow;
    }
  }

  Stream<QuerySnapshot> getAllTrip() {
    if (userId == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection("trips")
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Stream<DocumentSnapshot> getTripDetails(String? trip_id) {
    return FirebaseFirestore.instance
        .collection("trips")
        .doc(trip_id)
        .snapshots();
  }

  Future<void> updateTripName(Map<String, dynamic> newName, String documentId) async {
    try {
      await FirebaseFirestore.instance
          .collection("trips")
          .doc(documentId)
          .update(newName);
    } catch (e) {
      debugPrint("Error in updateTripName: $e");
      rethrow;
    }
  }

  Future<void> deleteTrip(String documentId) async {
    try {
      await FirebaseFirestore.instance
          .collection("trips")
          .doc(documentId)
          .delete();
    } catch (e) {
      debugPrint("Error in deleteTrip: $e");
      rethrow;
    }
  }

  Stream<QuerySnapshot> getPlacesInTrip(String? trip_documentId) {
    return FirebaseFirestore.instance
        .collection("trips")
        .doc(trip_documentId)
        .collection("trip_activities")
        .snapshots();
  }

  Stream<DocumentSnapshot> getPlaceDetails(String place_id) {
    return FirebaseFirestore.instance
        .collection("tourist_attractions")
        .doc(place_id)
        .snapshots();
  }

  Future<void> updateProvinceInDay(String? trip_id, String day_id, List<String> provinces) async {
    try {
      await FirebaseFirestore.instance
          .collection("trips")
          .doc(trip_id)
          .collection("trip_activities")
          .doc(day_id)
          .set({"provinces": provinces}, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error in updateProvinceInDay: $e");
      rethrow;
    }
  }

  Stream<List<String>> hasProvince(String? trip_id, String day_id) {
    return FirebaseFirestore.instance
        .collection("trips")
        .doc(trip_id)
        .collection("trip_activities")
        .doc(day_id)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return [];
          return List<String>.from(doc.data()?['provinces'] ?? []);
        });
  }

  Stream<QuerySnapshot> getPlacesinDay(String? trip_documentId, String day_id) {
    return FirebaseFirestore.instance
        .collection("trips")
        .doc(trip_documentId)
        .collection("trip_activities")
        .doc(day_id)
        .collection("places")
        .orderBy("time", descending: false)
        .snapshots();
  }

  Stream<QuerySnapshot> getAllTouristAttraction({String? orderByField}) {
    var collection = FirebaseFirestore.instance.collection("tourist_attractions");

    if (orderByField != null && orderByField.isNotEmpty) {
      return collection.orderBy(orderByField).snapshots();
    } else {
      return collection.orderBy("name").snapshots();
    }
  }

  Future<void> addPlace(String? trip_id, String day_id, String place_id,
      String place_name, GeoPoint location) async {
    try {
      await FirebaseFirestore.instance
          .collection("trips")
          .doc(trip_id)
          .collection("trip_activities")
          .doc(day_id)
          .collection("places")
          .add({
        "tourist_attractions_id": place_id,
        "name": place_name,
        "time": FieldValue.serverTimestamp(),
        "note": "",
        "addedAt": FieldValue.serverTimestamp(),
        "location": location
      });
    } catch (e) {
      debugPrint("Error in addPlace: $e");
      rethrow;
    }
  }

  Future<void> updateTimeActivities(String? trip_id, String day_id,
      String activities_id, TimeOfDay? newTime) async {
    if (newTime == null) return;

    DateTime? dayDate;
    try {
      dayDate = DateFormat("d-M-yyyy").parse(day_id);
    } catch (e) {
      debugPrint("Invalid day_id format: $e");
      return;
    }

    final newDateTime = DateTime(
      dayDate.year,
      dayDate.month,
      dayDate.day,
      newTime.hour,
      newTime.minute,
    );

    try {
      await FirebaseFirestore.instance
          .collection("trips")
          .doc(trip_id)
          .collection("trip_activities")
          .doc(day_id)
          .collection("places")
          .doc(activities_id)
          .update({"time": newDateTime});
    } catch (e) {
      debugPrint("Error in updateTimeActivities: $e");
      rethrow;
    }
  }

  // ----------------- Favorite System -----------------
  Future<void> addFavorite(String place_id, String place_name,
      List<dynamic> place_types, String place_province, GeoPoint place_location) async {
    final uid = userId;
    if (uid == null) throw Exception("User not logged in");

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("favorites")
          .doc(place_id)
          .set({
        "tourist_attractions_id": place_id,
        "name": place_name,
        "type": place_types,
        "province": place_province,
        "location": place_location,
        "addedAt": FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection("tourist_attractions")
          .doc(place_id)
          .update({"likes": FieldValue.increment(1)});
    } catch (e) {
      debugPrint("Error in addFavorite: $e");
      rethrow;
    }
  }

  Future<void> deleteFavorite(String place_id) async {
    final uid = userId;
    if (uid == null) throw Exception("User not logged in");

    WriteBatch batch = FirebaseFirestore.instance.batch();
    final favRef = FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(place_id);
    batch.delete(favRef);

    final placeRef = FirebaseFirestore.instance
        .collection("tourist_attractions")
        .doc(place_id);
    batch.update(placeRef, {"likes": FieldValue.increment(-1)});

    try {
      await batch.commit();
    } catch (e) {
      debugPrint("Error in deleteFavorite: $e");
      rethrow;
    }
  }

  Stream<bool> isFavorite(String place_id) {
    final uid = userId;
    if (uid == null) return Stream.value(false);

    return FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(place_id)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  Stream<QuerySnapshot> getFavorite() {
    final uid = userId;
    if (uid == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .orderBy('name')
        .snapshots();
  }

  Future<void> updateInterest(List<String> selectedInterests) async {
    final uid = userId;
    if (uid == null) throw Exception("User not logged in");

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({"interests": selectedInterests}, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error in updateInterest: $e");
      rethrow;
    }
  }

  // ----------------- Get All Trip Places -----------------
  Future<List<DocumentSnapshot>> getTripPlaces(String tripId) async {
    try {
      final tripActivitiesSnapshot = await FirebaseFirestore.instance
          .collection("trips")
          .doc(tripId)
          .collection("trip_activities")
          .get();

      final futures = tripActivitiesSnapshot.docs.map((dayDoc) {
        return FirebaseFirestore.instance
            .collection("trips")
            .doc(tripId)
            .collection("trip_activities")
            .doc(dayDoc.id)
            .collection("places")
            .get();
      }).toList();

      final results = await Future.wait(futures);

      List<DocumentSnapshot> allPlaces = [];
      for (var snapshot in results) {
        allPlaces.addAll(snapshot.docs);
      }

      return allPlaces;
    } catch (e) {
      debugPrint("Error in getTripPlaces: $e");
      return [];
    }
  }
}
