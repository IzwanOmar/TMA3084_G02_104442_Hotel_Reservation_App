
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class StayEaseMapPage extends StatefulWidget {
  const StayEaseMapPage({super.key});

  @override
  State<StayEaseMapPage> createState() => _StayEaseMapPageState();
}

class _StayEaseMapPageState extends State<StayEaseMapPage> {
  final MapController mapController = MapController();

  LatLng? currentLocation;
  String locationMessage = '';
  bool isLoadingLocation = false;

  // FCSIT, Universiti Malaysia Sarawak
  final LatLng fcsitLocation = const LatLng(1.4625, 110.4275);

  // StayEase Hotel location
  final LatLng hotelLocation = const LatLng(1.4620, 110.4285);

  Future<void> locateMe() async {
    setState(() {
      isLoadingLocation = true;
      locationMessage = '';
    });

    try {
      // Check location service
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          locationMessage =
              'Please enable your location service.';
        });
        return;
      }

      // Check location permission
      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          locationMessage =
              'Location permission denied. Please allow location access.';
        });
        return;
      }

      // Get current position
      Position position =
          await Geolocator.getCurrentPosition();

      final userLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      // Calculate distance to hotel
      final distance = Geolocator.distanceBetween(
        userLocation.latitude,
        userLocation.longitude,
        hotelLocation.latitude,
        hotelLocation.longitude,
      );

      setState(() {
        currentLocation = userLocation;

        locationMessage =
            'Your current location found!\n'
            'Nearest hotel: StayEase Hotel '
            '(${distance.toStringAsFixed(0)} metres away).';
      });

      // Move map to user's location
      mapController.move(userLocation, 16);
    } catch (e) {
      setState(() {
        locationMessage =
            'Unable to get your location. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingLocation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StayEase GPS & Map'),
        backgroundColor: const Color(0xFF174C45),
        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: fcsitLocation,
              initialZoom: 16,
            ),

            children: [
              // OpenStreetMap
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.example.hotel_reservation_app',
              ),

              // Map markers
              MarkerLayer(
                markers: [
                  // FCSIT Marker
                  Marker(
                    point: fcsitLocation,
                    width: 100,
                    height: 80,
                    child: const Column(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                        Text(
                          'FCSIT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // StayEase Hotel Marker
                  Marker(
                    point: hotelLocation,
                    width: 120,
                    height: 80,
                    child: const Column(
                      children: [
                        Icon(
                          Icons.hotel,
                          color: Colors.blue,
                          size: 35,
                        ),
                        Text(
                          'StayEase Hotel',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // User's Current Location Marker
                  if (currentLocation != null)
                    Marker(
                      point: currentLocation!,
                      width: 110,
                      height: 80,
                      child: const Column(
                        children: [
                          Icon(
                            Icons.my_location,
                            color: Colors.green,
                            size: 35,
                          ),
                          Text(
                            'You are here',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Locate Me Button
          Positioned(
            right: 16,
            bottom: 20,
            child: Tooltip(
              message: 'Locate Me',
              child: FloatingActionButton(
                onPressed:
                    isLoadingLocation ? null : locateMe,
                backgroundColor: const Color(0xFF174C45),
                child: isLoadingLocation
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Icon(
                        Icons.my_location,
                        color: Colors.white,
                      ),
              ),
            ),
          ),

          // Location and nearest hotel message
          if (locationMessage.isNotEmpty)
            Positioned(
              left: 16,
              right: 80,
              bottom: 20,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(locationMessage),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
