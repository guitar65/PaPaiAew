// scoring_service.dart

class Place {
  final String name;
  final String province;
  final double rating;
  final int likes;
  final double distance; // หน่วย: กิโลเมตร
  final List<String> placeTypes;

  Place({
    required this.name,
    required this.province,
    required this.rating,
    required this.likes,
    required this.distance,
    required this.placeTypes,
  });
}

class ScoringService {
  /// คำนวณคะแนนรวมแบบ normalized 0–1
  double calculateScore({
    required double rating,
    required int likes,
    required double distance,
    required List<String> userInterests,
    required List<String> placeTypes,
    Map<String, double>? weights,
  }) {
    // กำหนดค่าน้ำหนักเริ่มต้น
    final defaultWeights = {
      "rating": 0.3,
      "likes": 0.2,
      "distance": 0.3,
      "interest": 0.2,
    };

    final w = {...defaultWeights, ...?weights};

    // Normalization แต่ละปัจจัย
    final normalizedRating = rating.clamp(0, 5) / 5.0;
    final normalizedLikes = (likes / 100.0).clamp(0, 1);
    final normalizedDistance = distance <= 50 ? 1 - (distance / 50) : 0;

    // ตรวจสอบความสนใจตรงกับประเภทสถานที่หรือไม่
    final interestMatch =
        placeTypes.any((type) => userInterests.contains(type)) ? 1.0 : 0.0;

    // คำนวณคะแนนรวม (0–1)
    final score = (normalizedRating * w["rating"]!) +
        (normalizedLikes * w["likes"]!) +
        (normalizedDistance * w["distance"]!) +
        (interestMatch * w["interest"]!);

    return score;
  }

  /// คำนวณคะแนนจาก Place object โดยตรง (0–1)
  double calculatePlaceScore({
    required Place place,
    required List<String> userInterests,
    Map<String, double>? weights,
  }) {
    return calculateScore(
      rating: place.rating,
      likes: place.likes,
      distance: place.distance,
      userInterests: userInterests,
      placeTypes: place.placeTypes,
      weights: weights,
    );
  }

  /// แปลงคะแนน 0–1 เป็นระดับ 1–5
  int calculatePlaceScoreLevel({
    required Place place,
    required List<String> userInterests,
    Map<String, double>? weights,
  }) {
    final score = calculatePlaceScore(
      place: place,
      userInterests: userInterests,
      weights: weights,
    );

    int level = (score * 5).ceil();
    if (level < 1) level = 1;
    if (level > 5) level = 5;
    return level;
  }
}
