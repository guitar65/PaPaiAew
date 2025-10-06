import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'placeMap_screen.dart';
import '../service/database.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DetailPage extends StatefulWidget {
  final QueryDocumentSnapshot selectedItem;

  const DetailPage({super.key, required this.selectedItem});

  @override
  State<DetailPage> createState() => DetailPageState();
}

class DetailPageState extends State<DetailPage> {
  late final Map<String, dynamic> place_data;
  late String place_id;
  List<dynamic> reviews = [];

  Stream? TripStream;
  getontheload() async {
    TripStream = await DatabaseMethod().getAllTrip();
    setState(() {});
  }

  // * get review from Google Map API
  Future<void> getComment() async {
    // API key
    final String apiKey = dotenv.env['GMAPS_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      print('Error: API Key is missing in .env file.');
      return;
    }

    // ชื่อสถานที่
    final String placeId = place_data["mapID"];
    // endpoint หารหัสสถานที่
    final String endpointGetReview =
        //"https://places.googleapis.com/v1/places/ChIJs5ydyTiuEmsR0fRSlU0C7k0?fields=id,displayName&key=$apiKey";
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&language=th&fields=reviews&key=$apiKey";

    final urlGetReview = Uri.parse(endpointGetReview);

    final Map<String, String> headers = {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    };

    try {
      http.Response response = await http.get(urlGetReview, headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          reviews = data['result']['reviews'] ?? [];
        });
      } else {
        print('Failed to load data: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('An error occurred: $e');
    }
  }

  // * Trip Advisor
  // Future<void> getData() async {
  //   const String apiKey = '592B2B49FAEF4CD8A3AE8AEBD92DD175';
  //   final String placeName = place_data['name'];

  //   final String endpointSearch =
  //       'https://api.content.tripadvisor.com/api/v1/location/search?language=th&key=$apiKey&searchQuery=$placeName';

  //   final urlSearch = Uri.parse(endpointSearch);

  //   final Map<String, String> headers = {
  //     'Authorization': 'Bearer $apiKey',
  //     'Content-Type': 'application/json',
  //   };

  //   try {
  //     http.Response response = await http.get(urlSearch, headers: headers);
  //     if (response.statusCode == 200) {
  //       print(placeName);
  //       print('search data received');
  //       //print('Response body: ${response.body}');
  //       final Map<String, dynamic> decodedData = json.decode(response.body);

  //       if (decodedData.containsKey('data') && decodedData['data'] is List) {
  //         final List<dynamic> searchResults = decodedData['data'];

  //         for (var location in searchResults) {
  //           if (location["name"].toString().trim() == placeName.trim()) {
  //             final String locationId = location["location_id"];
  //             print(
  //               "Location Name : " +
  //                   location["name"] +
  //                   ", LocationID : " +
  //                   locationId,
  //             );

  //             //นำ locationId ที่ได้ ไปดึงคะแนนรีวิว
  //             final String endpointReview =
  //                 'https://api.content.tripadvisor.com/api/v1/location/$locationId/details?key=$apiKey';

  //             final urlReview = Uri.parse(endpointReview);

  //             try {
  //               http.Response responseReview = await http.get(
  //                 urlReview
  //               );
  //               if (responseReview.statusCode == 200) {
  //                 print('details data received');

  //                 final Map<String, dynamic> DetailData = json.decode(
  //                   responseReview.body,
  //                 );

  //                 final placeRating = DetailData["rating"];
  //                 print(
  //                         "Location Name : ${location["name"]} LocationID : $locationId , Rating : $placeRating"
  //                       );
  //                 // print(response.body);
  //               } else {
  //                 print('Failed to load data: ${responseReview.statusCode}');
  //                 print('Response body: ${responseReview.body}');
  //               }
  //             } catch (e) {
  //               print('An error occurred: $e');
  //             }
  //             break;
  //           }
  //         }
  //       } else {
  //         print('ไม่พบข้อมูลในคีย์ "data" หรือข้อมูลไม่ใช่ List');
  //       }
  //     } else {
  //       print('Failed to load data: ${response.statusCode}');
  //       print('Response body: ${response.body}');
  //     }
  //   } catch (e) {
  //     print('An error occurred: $e');
  //   }

  //   print("end");
  // }

  @override
  void initState() {
    getontheload();
    super.initState();

    place_data = widget.selectedItem.data() as Map<String, dynamic>;
    place_id = widget.selectedItem.id;

    getComment();
  }

  Widget allTripDetails(String place_id) {
    return StreamBuilder(
      stream: TripStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: snapshot.data.docs.length,
              itemBuilder: (context, index) {
                DocumentSnapshot trip_data = snapshot.data.docs[index];
                String trip_documentId = trip_data.id;
                String tripName = trip_data["name"];
                return Container(
                  margin: EdgeInsets.only(bottom: 10.0),
                  child: Material(
                    elevation: 5.0,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Ink(
                        padding: EdgeInsets.all(20),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(tripName, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
            : Container();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    //getData();
    print(place_id);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Detail', style: TextStyle(color: Color(0xffffffff))),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ส่วนรูปภาพ + ปุ่ม favorite + กล่องชื่อสถานที่
            Container(
              width: MediaQuery.sizeOf(context).width,
              height: 338,
              child: Stack(
                children: [
                  // ===== รูปภาพ =====
                  Image.network(
                    place_data['images'][0],
                    width: MediaQuery.sizeOf(context).width,
                    height: 338,
                    fit: BoxFit.cover,
                  ),

                  // ===== ปุ่ม Favorite มุมขวาบน =====
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0x47878383), Color(0xA0D8D4D4)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => PlaceMapPage(
                                          selectedItem: place_data["location"],
                                        ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.map, color: Colors.white,),
                            ),
                          ),
                          StreamBuilder(
                            stream: DatabaseMethod().isFavorite(place_id),
                            builder: (context, snapshot) {
                              final isFavorite = snapshot.data ?? false;

                              return Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0x47878383),
                                      Color(0xA0D8D4D4),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color:
                                        isFavorite ? Colors.red : Colors.grey,
                                  ),
                                  onPressed: () {
                                    if (isFavorite) {
                                      DatabaseMethod()
                                          .deleteFavorite(place_id)
                                          .then((_) {
                                            Fluttertoast.showToast(
                                              msg: "ลบสำเร็จ",
                                            );
                                          });
                                    } else {
                                      DatabaseMethod()
                                          .addFavorite(
                                            place_id,
                                            place_data["name"],
                                            place_data["type"],
                                            place_data["province"],
                                            place_data["location"],
                                          )
                                          .then((_) {
                                            Fluttertoast.showToast(
                                              msg: "เพิ่มสำเร็จ",
                                            );
                                          });
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ===== กล่องชื่อสถานที่ทับด้านล่าง =====
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              place_data['name'],
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const Icon(Icons.star, color: Colors.orange),
                          const SizedBox(width: 5),
                          Text(place_data['rating'].toString()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== เนื้อหาอื่น ๆ ต่อด้านล่าง =====
            Container(
              width: MediaQuery.sizeOf(context).width,
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Wrap(
                        spacing: 8.0, // ระยะห่างแนวนอนระหว่างแต่ละ Chip
                        runSpacing: 4.0, // ระยะห่างแนวตั้งเมื่อขึ้นบรรทัดใหม่
                        children:
                            (place_data['type']
                                    is List) // ? ตรวจสอบว่าเป็น List หรือไม่
                                ? (place_data['type']
                                        as List) // ? ถ้าเป็น List ให้ Cast เป็น List (dynamic)
                                    .map((dynamic type) {
                                      // วนลูปแต่ละ element โดยที่ type เป็น dynamic
                                      if (type is String) {
                                        // ? ตรวจสอบว่าแต่ละ element เป็น String หรือไม่
                                        return Chip(
                                          label: Text(type),
                                          backgroundColor: const Color.fromARGB(
                                            255,
                                            243,
                                            249,
                                            255,
                                          ),
                                          labelStyle: TextStyle(
                                            color: Colors.blue.shade700,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink(); // ? ถ้าไม่ใช่ String ให้คืน Widget เปล่า
                                    })
                                    .toList()
                                : [], // ? ถ้า data['type'] ไม่ใช่ List ให้คืน List เปล่า
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: const EdgeInsets.only(
                      top: 10,
                      bottom: 10,
                    ), // space รอบ Column
                    padding: const EdgeInsets.all(8), // space ภายใน Column
                    child: Row(
                      children: [
                        Icon(Icons.location_on),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "${place_data["address"]}",
                            softWrap: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "รีวิว :",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  ...reviews.map((review) {
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      child: ListTile(
                        leading: Icon(Icons.person),
                        title: Text(review['author_name'] ?? "ไม่ทราบชื่อ"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(
                                (review['rating'] ?? 0).toInt(),
                                (i) => Icon(
                                  Icons.star,
                                  color: Colors.orange,
                                  size: 16,
                                ),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(review['text'] ?? ""),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future _displayBottomSheet(BuildContext context, String place_id) {
    return showModalBottomSheet(
      context: context,
      builder:
          (context) => ListView(
            children: [
              Container(
                margin: EdgeInsets.only(top: 16.0),
                child: Text(
                  "เพิ่มลงในแผนการเดินทางที่มีอยู่",
                  textAlign: TextAlign.center,
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10.0),
                child: allTripDetails(place_id),
              ),
            ],
          ),
    );
  }

  // Future _addToTrip(String trip_documentId, String place_id, String placeName) {
  //   return DatabaseMethod().addPlace(trip_documentId, place_id).then((value) {
  //     Fluttertoast.showToast(
  //       msg: "เพิ่มสำเร็จ",
  //       toastLength: Toast.LENGTH_SHORT,
  //       gravity: ToastGravity.CENTER,
  //       timeInSecForIosWeb: 1,
  //       backgroundColor: const Color.fromARGB(255, 38, 148, 42),
  //       textColor: Colors.white,
  //       fontSize: 16.0,
  //     );
  //   });
  // }
}
