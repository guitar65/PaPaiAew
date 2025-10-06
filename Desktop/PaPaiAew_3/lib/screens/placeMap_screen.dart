import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlaceMapPage extends StatefulWidget {
  final GeoPoint? selectedItem;

  const PlaceMapPage({super.key, required this.selectedItem});

  @override
  State<PlaceMapPage> createState() => PlaceMapState();
}

class PlaceMapState extends State<PlaceMapPage> {

  //default เป็นตำแหน่งประตูท่าแพ
  //ถ้าใน firebase ยังไม่มีข้อมูลตำแหน่งของสถานที่ไหน จะปรากฏหมุดเป็นประตูท่าแพ
  double _latitude = 18.787927440019587;
  double _longitude = 98.99335425305762;

  @override
  void initState() {
    super.initState();
    if (widget.selectedItem != null) {
      final geoPoint = widget.selectedItem!;
      _latitude = geoPoint.latitude;
      _longitude = geoPoint.longitude;
    }

    print(_latitude);
    print(_longitude);
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    //final authService = Provider.of<AuthService>(context, listen: false);
    final User? currentUser = Provider.of<User?>(context);
    // final User? currentUser = _auth.currentUser;
    final _initialCameraPosition = CameraPosition(
      target: LatLng(_latitude, _longitude),
      zoom: 18.5,
    );

    late GoogleMapController? _googleMapController;

    @override
    void dispose() {
      _googleMapController?.dispose();
      super.dispose();
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('ดูในแผนที่', style: TextStyle(color: Color(0xffffffff))),
        backgroundColor: Colors.deepPurple,
      ),
      body: GoogleMap(
        myLocationButtonEnabled: true,
        zoomControlsEnabled: false,
        initialCameraPosition: _initialCameraPosition,
        onMapCreated: (controller) => _googleMapController = controller,
        markers: {
          Marker(
            markerId: MarkerId("this_place_location"),
            position: LatLng(_latitude, _longitude),
          ),
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        onPressed:
            () => _googleMapController?.animateCamera(
              CameraUpdate.newCameraPosition(_initialCameraPosition),
            ),
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }
}
