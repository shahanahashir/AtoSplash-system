import 'dart:convert';

import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
//for file handle
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'dart:typed_data';
//end file

// 📦📦📦 LOCATION IMPORTS START 📦📦📦
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
// 📦📦📦 LOCATION IMPORTS END 📦📦📦

void main(){
  runApp(myprofile());
}

class myprofile extends StatelessWidget {
  const myprofile({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: myprofilesub(),);
  }
}

class myprofilesub extends StatefulWidget {
  const myprofilesub({super.key});

  @override
  State<myprofilesub> createState() => _myprofilesubState();
}

class _myprofilesubState extends State<myprofilesub> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController house_name = TextEditingController();
  TextEditingController place = TextEditingController();
  TextEditingController post = TextEditingController();
  TextEditingController pin = TextEditingController();
  // TextEditingController latitude = TextEditingController();
  // TextEditingController longitude = TextEditingController();
  // 📍📍📍 LOCATION VARIABLES START 📍📍📍
  LatLng? selectedLocation;
  final MapController _mapController = MapController();
  bool _gettingLocation = false;
  // 📍📍📍 LOCATION VARIABLES END 📍📍📍

  final _formKey =GlobalKey<FormState>();
  String image = "";
  String latitude = "";
  String longitude = "";

// 📸 FILE UPLOAD VARIABLES
  PlatformFile? _selectedFile;
  Uint8List? _webFileBytes;
  String? _result;
  bool _isLoading = false;
// end file variable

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


  // 📸 PICK FILE FUNCTION add in pubsec "file_picker: ^8.0.7" below of http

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

  // 📸 END FILE PICK SECTION

  Future<void> loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/profile_data"),body: {"user_id":prefs.getString("user_id").toString()});
    var response = json.decode(data.body);
    name.text = response['name'].toString();
    email.text = response['email'].toString();
    phone.text = response['phone'].toString();
    house_name.text = response['house_name'].toString();
    place.text = response['place'].toString();
    post.text = response['post'].toString();
    pin.text = response['pin'].toString();
    // latitude.text = response['latitude'].toString();
    // longitude.text = response['longitude'].toString();
    setState(() {
      image = prefs.getString("url").toString()+response['image'].toString();
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("My Profile"),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(child: Text("Dashboard")),
            ListTile(
                leading: Icon(Icons.home,size: 30,),
                title: Text("Dashboard",style: TextStyle(fontSize: 18),),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>homepagesub()));
                }
            ),
            ListTile(
                leading: Icon(Icons.password,size: 30,),
                title: Text("Change Password",style: TextStyle(fontSize: 18),),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>changepassword()));
                }
            ),
            ListTile(
                leading: Icon(Icons.logout,size: 30,),
                title: Text("Logout",style: TextStyle(fontSize: 18),),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>loginssub()));
                }
            ),
          ],
        ),
      ),
      body:Center(
        child: SizedBox(width: 350,
          child: SingleChildScrollView(
            child:Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 7,),
                  // image display

                  CircleAvatar(
                    radius: 70,
                    backgroundImage: NetworkImage(image,),
                  ),

                  //end display
                  SizedBox(height: 7,),
                  SizedBox(
                    height: 60,
                    width: 150,

                  // 📸 FILE SELECTOR BUTTON + PREVIEW

                    child:ElevatedButton.icon(
                      icon: Icon(Icons.upload_file),
                      label: Text("Select File"),
                      onPressed: _pickFile,
                  ),
                  ),
                  if (_selectedFile != null) ...[
                    SizedBox(height: 10),
                    Text("Selected: ${_selectedFile!.name}"),
                  ],
                  //end file button

                  SizedBox(height: 7,),
                  // name
                  TextFormField(
                    controller: name,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Name",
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
                    readOnly: true,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Email",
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
                      labelText: "Phone number",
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
                      labelText: "House name",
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
                      labelText: "Place",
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
                      labelText: "POST",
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
                      labelText: "Pincode",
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
                  // SizedBox(height: 7,),
                  // image
                  // Image.network(image,
                  //   width: 100,
                  //   height: 100,
                  // ),
                  // ElevatedButton(onPressed: (){
                  //
                  // },
                  //     child: Text("Select image from Gallery")
                  // ),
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
                          latitude = point.latitude.toString();
                          longitude = point.longitude.toString();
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
                  //  button update profile
                  SizedBox(
                    width: 350,
                    height: 50,
                    child: ElevatedButton(

                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          SharedPreferences prefs = await SharedPreferences
                              .getInstance();
                          // 🌐 SERVER REQUEST (POST to Django)
                          var data = await http.MultipartRequest('POST',Uri.parse("${prefs.getString("url").toString()}/user_profile_flutter"), );

                          data.fields['user_id'] = prefs.getString("user_id").toString();
                          data.fields['name'] = name.text;
                          data.fields['email'] = email.text;
                          data.fields['phone'] = phone.text;
                          data.fields['house_name'] = house_name.text;
                          data.fields['place'] = place.text;
                          data.fields['post'] = post.text;
                          data.fields['pin'] = pin.text;
                          data.fields['latitude'] = latitude.toString();
                          data.fields['longitude'] = longitude.toString();
                         if(_selectedFile != null)//if new image is selected then add otherwise previous image is selected
                           {
                             if (kIsWeb) {
                               data.files.add(http.MultipartFile.fromBytes(
                                 'file',
                                 _webFileBytes!,
                                 filename: _selectedFile!.name,
                               ));
                             } else {
                               data.files.add(await http.MultipartFile.fromPath(
                                 'file',
                                 _selectedFile!.path!,
                               ));
                             }
                           }
                          // 🌐 END SERVER UPLOAD SECTION

                          var streamedResponse = await data.send();
                          var response = await http.Response.fromStream(streamedResponse);
                          var decodedata = jsonDecode(response.body);



                          if (decodedata['status'] == "Updated successfully") {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text("Updated successfully"),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 3),
                            ));
                          }
                          else if (decodedata['status'] == "No Change!") {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                              content: Text("No Change!"),
                              backgroundColor: Colors.grey,
                              duration: Duration(seconds: 3),
                            ));
                          }

                          Navigator.pushReplacement(context, MaterialPageRoute(
                              builder: (context) => homepagesub()));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        "Update",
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

