import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart'; // ✅ NEW
import '/services/location_service.dart';
import '/services/checkin_service.dart';
import 'history_screen.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.title});
  final String title;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ✅ Fair model（不需要手写 address）
class Fair {
  final String name;
  final double lat;
  final double lng;
  final int points;

  Fair(this.name, this.lat, this.lng, this.points);
}

class _HomeScreenState extends State<HomeScreen> {
  String locationText = 'No location.';
  String status = "Not At Fair";
  String fairAddress = "Loading..."; // ✅ NEW

  double? currentLat;
  double? currentLng;

  // ✅ 3 fairs（只用 lat/lng）
  final List<Fair> fairs = [
    Fair("SUC Job Fair", 1.533605, 103.681990, 10),
    Fair("UTM Education Fair", 1.559125, 103.638788, 15),
    Fair("Sunway College Job Fair", 1.559719, 103.779805, 20),
  ];

  Fair? nearestFair;

  static const double allowedRadius = 100; // meter

  int totalPoints = 0;

  @override
  void initState() {
    super.initState();
    _getLocation();
    loadPoints();
  }

  Future<void> loadPoints() async {
    int points = await CheckInService.getTotalPoints();
    setState(() {
      totalPoints = points;
    });
  }

  // ✅ 获取用户位置
  Future<void> _getLocation() async {
    setState(() {
      locationText = "Getting location...";
    });

    try {
      final service = LocationService();
      final position = await service.getCurrentLocation();
      final address = await service.getAddressFromCoordinates(position);

      setState(() {
        currentLat = position.latitude;
        currentLng = position.longitude;
        locationText = address;
      });

      _findNearestFair();

    } catch (e) {
      setState(() {
        locationText = "Error getting location";
      });
    }
  }

  // ✅ 找最近 fair
  void _findNearestFair() {
    if (currentLat == null || currentLng == null) return;

    double minDistance = double.infinity;
    Fair? closest;

    for (var fair in fairs) {
      double distance = Geolocator.distanceBetween(
        currentLat!,
        currentLng!,
        fair.lat,
        fair.lng,
      );

      if (distance < minDistance) {
        minDistance = distance;
        closest = fair;
      }
    }

    setState(() {
      nearestFair = closest;
      status = minDistance <= allowedRadius ? "At Fair" : "Not At Fair";
      fairAddress = "Loading..."; // reset
    });

    _loadFairAddress(); // ✅ 获取 fair 地址
  }

  // ✅ lat/lng → address
  Future<String> _getFairAddress(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isEmpty) return "Unknown address";

      final place = placemarks.first;

      return [
        place.name,
        place.locality,
        place.administrativeArea,
        place.country
      ]
          .where((e) => e != null && e.isNotEmpty)
          .join(", ");
    } catch (e) {
      return "Address unavailable";
    }
  }

  // ✅ 加载 fair address
  Future<void> _loadFairAddress() async {
    if (nearestFair == null) return;

    String address = await _getFairAddress(
      nearestFair!.lat,
      nearestFair!.lng,
    );

    setState(() {
      fairAddress = address;
    });
  }

  Future<void> checkIn() async {
    if (nearestFair == null) return;

    if (status == "At Fair") {
      await CheckInService.addCheckIn(
        nearestFair!.name,
        nearestFair!.points,
        locationText,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Center(child: Text("Check-In Successful"))),
      );

      loadPoints();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Center(child: Text("Not within fair location")),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    LatLng center = nearestFair != null
        ? LatLng(nearestFair!.lat, nearestFair!.lng)
        : const LatLng(1.5336, 103.6819);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.internship_checkin',
              ),

              if (nearestFair != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(nearestFair!.lat, nearestFair!.lng),
                      radius: allowedRadius,
                      useRadiusInMeter: true,
                      color: Colors.blue.withOpacity(0.2),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),

              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(currentLat ?? 0, currentLng ?? 0),
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on,
                        color: Colors.red, size: 40),
                  ),

                  ...fairs.map((fair) => Marker(
                        point: LatLng(fair.lat, fair.lng),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.flag,
                            color: Colors.blue, size: 35),
                      )),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Text(locationText, textAlign: TextAlign.center),

                  const SizedBox(height: 10),

                  if (nearestFair != null) ...[
                    Text("Nearest Fair: ${nearestFair!.name}"),
                    Text("Points: ${nearestFair!.points}"),
                    Text("Address: $fairAddress"), // ✅ FINAL RESULT
                  ],

                  const SizedBox(height: 10),

                  Text(
                    "Status: $status",
                    style: TextStyle(
                      color: status == "At Fair"
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text("Total Points: $totalPoints"),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: _getLocation,
                    child: const Text("Refresh Location"),
                  ),

                  ElevatedButton(
                    onPressed: checkIn,
                    child: const Text("Join Fair"),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryScreen(),
                        ),
                      );
                    },
                    child: const Text("View History"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}