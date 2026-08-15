import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'dart:typed_data';

// 📦📦📦 LOCATION IMPORTS START 📦📦📦
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
// 📦📦📦 LOCATION IMPORTS END 📦📦📦



void main(){
  runApp(register());
}

class register extends StatelessWidget {
  const register({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: registersub(),);
  }
}

class registersub extends StatefulWidget {
  const registersub({super.key});

  @override
  State<registersub> createState() => _registersubState();
}

class _registersubState extends State<registersub> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController house_name = TextEditingController();
  TextEditingController place = TextEditingController();
  TextEditingController post = TextEditingController();
  TextEditingController pin = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController confirmpassword = TextEditingController();
  // TextEditingController latitude = TextEditingController();
  // TextEditingController longitude = TextEditingController();


  // 📍📍📍 LOCATION VARIABLES START 📍📍📍
  LatLng? selectedLocation;
  final MapController _mapController = MapController();
  bool _gettingLocation = false;
  // 📍📍📍 LOCATION VARIABLES END 📍📍📍


  final _formKey = GlobalKey<FormState>();
  bool _isHidden = true;
  bool _isHidden1 = true;

  PlatformFile? _selectedFile;
  Uint8List? _webFileBytes;
  String? latitude;
  String? longitude;
  String? _result;
  bool _isLoading = false;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.any, // Any file type allowed
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.first;
        _result = null;
      });

      if (kIsWeb) {
        _webFileBytes = result.files.first.bytes;
      }
    }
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

  void _togglePasswordView() {
    setState(() {
      _isHidden = !_isHidden;
    });
  }
  void _togglePasswordView1() {
    setState(() {
      _isHidden1 = !_isHidden1;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Registration"),
      ),
      body: Center(
        child: SizedBox(width: 350,
          child: SingleChildScrollView(
            child:Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 7,),
                  // name
                  TextFormField(
                    controller: name,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your Name",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(value)) {
                        return 'Please enter a valid name (letters only)';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // email
                  TextFormField(
                    controller: email,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your Email",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
                      if (!emailRegex.hasMatch(value)) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // phone number
                  TextFormField(
                    controller: phone,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your phone number",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your phone number';
                      }
                      if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                        return 'Please enter a valid 10-digit phone number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // house name
                  TextFormField(
                    controller: house_name,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your House name",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter House name';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // place
                  TextFormField(
                    controller: place,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your Place",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a place';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // post
                  TextFormField(
                    controller: post,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your POST",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a POST';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // pin
                  TextFormField(
                    controller: pin,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Enter your Pincode",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your pincode';
                      }
                      if (!RegExp(r'^\d{6}$').hasMatch(value)) {
                        return 'Please enter a valid 6-digit pincode';
                      }
                      return null;
                    },
                  ),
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
                          print(".................................................${selectedLocation}");
                          print(".................................................${selectedLocation?.latitude}");
                          print(".................................................${selectedLocation?.longitude}");
                          latitude = point.latitude.toString();
                          longitude = point.longitude.toString();
                          print(".................................................${latitude}");
                          print(".................................................${longitude}");

                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                          'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.autosplash_app.app.package', // Add this for mobile
                          subdomains: const ['a', 'b', 'c'],
                        ),
                        if (selectedLocation != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: selectedLocation!,
                                // latitude = selectedLocation.latitude.toString(),
                                // longitude = selectedLocation.longitude.toString(),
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
                  // password
                  TextFormField(
                    controller: password,
                    style: TextStyle(color: Colors.black),
                    obscureText: _isHidden,
                    decoration: InputDecoration(
                      labelText: "Enter your password",
                      border: OutlineInputBorder(),

                      suffixIcon: GestureDetector(
                        onTap: _togglePasswordView,
                        child: Icon(
                          _isHidden ? Icons.visibility : Icons.visibility_off, // Add this line
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters long';
                      }
                      if (!value.contains(RegExp(r'[A-Z]'))) {
                        return 'Password must contain at least one uppercase letter';
                      }
                      if (!value.contains(RegExp(r'[0-9]'))) {
                        return 'Password must contain at least one number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // confirm password
                  TextFormField(
                    controller: confirmpassword,
                    style: TextStyle(color: Colors.black),
                    obscureText: _isHidden1,
                    decoration: InputDecoration(
                      labelText: "Enter same password",
                      border: OutlineInputBorder(),

                      suffixIcon: GestureDetector(
                        onTap: _togglePasswordView1,
                        child: Icon(
                          _isHidden1 ? Icons.visibility : Icons.visibility_off, // Add this line
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters long';
                      }
                      if (!value.contains(RegExp(r'[A-Z]'))) {
                        return 'Password must contain at least one uppercase letter';
                      }
                      if (!value.contains(RegExp(r'[0-9]'))) {
                        return 'Password must contain at least one number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 7,),
                  // getting image from the user
                  SizedBox(
                    width: 350,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: Icon(Icons.photo_library),
                      label: Text("Select image from Gallery",style: TextStyle(color: Colors.blue,),),
                    ),
                  ),
                  if (_selectedFile != null) ...[
                    SizedBox(height: 10),
                    Text("Selected: ${_selectedFile!.name}"),
                  ],
                  SizedBox(height: 7,),
                  // register
                  SizedBox(
                    width: 350,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {

                        print("object");

                        if (_formKey.currentState!.validate()) {
                          if (password.text == confirmpassword.text) {
                            SharedPreferences prefs =await SharedPreferences.getInstance();
                            print("object");

                            var data = await http.MultipartRequest('POST',Uri.parse("${prefs.getString("url").toString()}/register_flutter"),);
                            // datas sending to Djnago because of file uploading
                            data.fields['name'] = name.text;
                            data.fields['email'] = email.text;
                            data.fields['phone'] = phone.text;
                            data.fields['house_name'] = house_name.text;
                            data.fields['place'] = place.text;
                            data.fields['post'] = post.text;
                            data.fields['pin'] = pin.text;
                            data.fields['password'] = password.text;
                            data.fields['latitude'] = latitude.toString();
                            data.fields['longitude'] = longitude.toString();
                            //file sending to django
                            if (kIsWeb) {
                              // for web site
                              data.files.add(http.MultipartFile.fromBytes(
                                'file',
                                _webFileBytes!,
                                filename: _selectedFile!.name,
                              ));
                            } else {
                              //for phone
                              data.files.add(await http.MultipartFile.fromPath(
                                'file',
                                _selectedFile!.path!,
                              ));
                            }
                            var streamedResponse = await data.send();
                            var response = await http.Response.fromStream(streamedResponse);
                            var decodedata = jsonDecode(response.body);

                            if (decodedata['status'] == "Email alredy existed") {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Email alredy existed"),
                                duration: Duration(seconds: 5),
                                backgroundColor: Colors.grey,
                              ));
                            }
                            else if (decodedata['status'] ==
                                "Registered Successfully") {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Registered Successfully"),
                                duration: Duration(seconds: 5),
                                backgroundColor: Colors.green,
                              ));
                            }
                            Navigator.pushReplacement(
                                context, MaterialPageRoute(
                                builder: (context) => loginssub())
                            );
                          }
                          else {
                            print("object.......");

                           ScaffoldMessenger.of(context).showSnackBar( SnackBar(
                             content: Text('Enter same password'),
                             duration: Duration(seconds: 5),
                             backgroundColor: Colors.grey,
                           )
                           );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        "Register",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 7,),
                ],
              ),
            )
          ),
        ),
      ),

    );
  }
}
