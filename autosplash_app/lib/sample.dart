// 📦📦📦 LOCATION IMPORTS START 📦📦📦
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
// 📦📦📦 LOCATION IMPORTS END 📦📦📦

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:wate_management/login.dart';

class Register extends StatelessWidget {
  const Register({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Registersub();
  }
}

class Registersub extends StatefulWidget {
  const Registersub({Key? key}) : super(key: key);

  @override
  State<Registersub> createState() => _RegistersubState();
}

class _RegistersubState extends State<Registersub> {
  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController housename = TextEditingController();
  final TextEditingController post = TextEditingController();
  final TextEditingController pin = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  String? selectedAreaId;
  List<Map<String, String>> areaList = [];

  // 📍📍📍 LOCATION VARIABLES START 📍📍📍
  LatLng? selectedLocation;
  final MapController _mapController = MapController();
  bool _gettingLocation = false;
  // 📍📍📍 LOCATION VARIABLES END 📍📍📍

  bool _isLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    fetchAreas();
  }

  // 📍📍📍 LOCATION LOGIC START 📍📍📍
  Future<void> _useCurrentLocation() async {
    setState(() => _gettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack("Enable location services", Colors.orange);
        setState(() => _gettingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showSnack("Location permission denied", Colors.red);
        setState(() => _gettingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      LatLng current =
      LatLng(position.latitude, position.longitude);

      setState(() {
        selectedLocation = current;
        _gettingLocation = false;
      });

      _mapController.move(current, 15);
      _showSnack("Location captured successfully", Colors.green);
    } catch (e) {
      _showSnack("Error getting location", Colors.red);
      setState(() => _gettingLocation = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }
  // 📍📍📍 LOCATION LOGIC END 📍📍📍

  Future<void> fetchAreas() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    final response =
    await http.get(Uri.parse("${sh.getString('ip')}/loadPanchayath"));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      if (body['status'] == 'ok') {
        setState(() {
          areaList = List<Map<String, String>>.from(
            body['data'].map((e) => {
              "id": e['id'].toString(),
              "panchayath": e['panchayath'].toString(),
            }),
          );
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || selectedLocation == null) {
      _showSnack("Select location before submitting", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    SharedPreferences sh = await SharedPreferences.getInstance();
    final response = await http.post(
      Uri.parse("${sh.getString('ip')}/register_user"),
      body: {
        "name": name.text,
        "email": email.text,
        "phone": phone.text,
        "area": selectedAreaId!,
        "housename": housename.text,
        "post": post.text,
        "pin": pin.text,
        "latitude": selectedLocation!.latitude.toString(),
        "longitude": selectedLocation!.longitude.toString(),
        "password": password.text,
        "confirm_password": confirmPassword.text,
      },
    );

    setState(() => _isLoading = false);

    final data = json.decode(response.body);
    if (data['status'] == 'success') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const login()),
      );
    } else {
      _showSnack("Registration failed", Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
        backgroundColor: Colors.green[700],
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                // 🗺️🗺️🗺️ MAP LOCATION UI START 🗺️🗺️🗺️
                SizedBox(
                  height: 250,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: selectedLocation ??
                          LatLng(11.2588, 75.7804),
                      initialZoom: 12,
                      onTap: (_, point) {
                        setState(() => selectedLocation = point);
                        _mapController.move(point, 15);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                        'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                      ),
                      if (selectedLocation != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: selectedLocation!,
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                // 🗺️🗺️🗺️ MAP LOCATION UI END 🗺️🗺️🗺️

                const SizedBox(height: 12),

                // 📍📍📍 USE CURRENT LOCATION BUTTON START 📍📍📍
                ElevatedButton.icon(
                  onPressed:
                  _gettingLocation ? null : _useCurrentLocation,
                  icon: _gettingLocation
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.my_location),
                  label: Text(_gettingLocation
                      ? "Getting Location..."
                      : "Use Current Location"),
                ),
                // 📍📍📍 USE CURRENT LOCATION BUTTON END 📍📍📍

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _submitForm,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text("CREATE ACCOUNT"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* 📍📍📍 LOCATION PICKER SCREEN START 📍📍📍 */
class LocationPicker extends StatefulWidget {
  final LatLng initial;
  const LocationPicker({Key? key, required this.initial}) : super(key: key);

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  late LatLng picked;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pick Location"),
        backgroundColor: Colors.green,
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: picked,
          initialZoom: 13,
          onTap: (_, point) => setState(() => picked = point),
        ),
        children: [
          TileLayer(
            urlTemplate:
            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: picked,
                child: const Icon(Icons.location_on,
                    color: Colors.red, size: 40),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pop(context, picked),
        child: const Icon(Icons.check),
      ),
    );
  }
}
/* 📍📍📍 LOCATION PICKER SCREEN END 📍📍📍 */