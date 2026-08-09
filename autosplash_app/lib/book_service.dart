import 'dart:convert';

import 'package:autosplash_app/booking_status.dart';
import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:autosplash_app/view_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


void main(){
  runApp(book_service());
}

class book_service extends StatelessWidget {
  const book_service({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: book_servicesub(),);
  }
}

class book_servicesub extends StatefulWidget {
  const book_servicesub({super.key});

  @override
  State<book_servicesub> createState() => _book_servicesubState();
}

class _book_servicesubState extends State<book_servicesub> {
  TextEditingController booking_date = TextEditingController();
  TextEditingController booking_time = TextEditingController();
  TextEditingController latitude = TextEditingController();
  TextEditingController longitude = TextEditingController();
  TextEditingController vehicle_name = TextEditingController();
  TextEditingController vehicle_number = TextEditingController();
  String delivery_option = "Pickup and Delivery";
  final _formKey =GlobalKey<FormState>();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Book Service Now"),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Text("Dashboard"),
            ),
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
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>changepasswordsub()));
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
      body: Center(
        child: SizedBox(width: 350,
          child: SingleChildScrollView(
            child:Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 35,),
                  //booking date
                  TextFormField(
                    controller: booking_date,
                    readOnly: true,
                    decoration: InputDecoration(
                        suffixIcon: IconButton(
                            icon: Icon(
                              Icons.calendar_today,
                            ),
                            onPressed: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                firstDate: DateTime.now().add(Duration(days: 2)),
                                lastDate: DateTime.now().add(Duration(days: 30)),
                              );
                              if(pickedDate != null){
                                booking_date.text = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                              }
                            }
                        ),
                        labelText: "Booking Date",
                        border: OutlineInputBorder()
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please select date';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20,),
                  //booking time
                  TextFormField(
                      controller: booking_time,
                      readOnly: true,
                      decoration: InputDecoration(
                          labelText: "Booking Time",
                          border: OutlineInputBorder()
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please select time';
                        }
                        return null;
                      },
                      onTap: () async {
                        TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if(pickedTime != null){
                          booking_time.text = "${pickedTime.hour}:${pickedTime.minute}";
                        }
                      }
                  ),
                  SizedBox(height: 20,),
                  // vehicle name
                  TextFormField(
                    controller: vehicle_name,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Vehicle Name",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your vehicle name';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20,),
                  // vehicle number
                  TextFormField(
                    controller: vehicle_number,
                    style: TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: "Vehicle Number",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your vehicle number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20,),
                  //delivery option
                  RadioListTile(
                    title: Text("Pickup and Delivery",style: TextStyle(color: Colors.black),),
                    value: "Pickup and Delivery",
                    groupValue: delivery_option,
                    onChanged: (value){
                      setState(() {
                        delivery_option = value!;
                      });
                    },
                  ),
                  SizedBox(height: 20,),
                  RadioListTile(
                    title: Text("Home Service",style: TextStyle(color: Colors.black),),
                    value: "Home Service",
                    groupValue: delivery_option,
                    onChanged: (value){
                      setState(() {
                        delivery_option = value!;
                      });
                    },
                  ),
                  SizedBox(height: 20,),
                  //latitude
                  TextFormField(
                    controller: latitude,
                    decoration: InputDecoration(
                        labelText: "Latitude",
                        border: OutlineInputBorder()
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter latitude';
                      }
                      // Parse to number
                      final lat = double.tryParse(value);
                      if (lat == null) {
                        return 'Please enter a valid decimal number';
                      }
                      // Check range (-90 to 90)
                      if (lat < -90.0 || lat > 90.0) {
                        return 'Latitude must be between -90 and 90';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20,),
                  //longitude
                  TextFormField(
                    controller: longitude,
                    decoration: InputDecoration(
                        labelText: "Longitude",
                        border: OutlineInputBorder()
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter longitude';
                      }
                      // Parse to number
                      final lng = double.tryParse(value);
                      if (lng == null) {
                        return 'Please enter a valid decimal number';
                      }
                      // Check range (-180 to 180)
                      if (lng < -180.0 || lng > 180.0) {
                        return 'Longitude must be between -180 and 180';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20,),
                  SizedBox(
                    width: 350,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async{
                        if (_formKey.currentState!.validate()) {
                          SharedPreferences prefs = await SharedPreferences.getInstance();
                          var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/book_service_flutter"),body: {"user_id":prefs.getString("user_id").toString(),"service_id":prefs.getString("service_id").toString(),"booking_date":booking_date.text,"booking_time":booking_time.text,"vehicle_name":vehicle_name.text,"vehicle_number":vehicle_number.text,"delivery_option":delivery_option,"latitude":latitude.text,"longitude":longitude.text});

                          var response = json.decode(data.body);
                          if(response['status'] == "You have already booked this service"){
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>view_servicesub()));
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("You have already booked this service"),
                                  backgroundColor: Colors.grey,
                                  duration: Duration(seconds: 3),
                                ));
                          }
                          else if(response['status'] == "Booked service successfully"){
                            Navigator.pushReplacement(context,MaterialPageRoute(builder: (context)=>booking_statussub()));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text("Booked service successfully"),
                              backgroundColor: Colors.grey,
                              duration: Duration(seconds: 3),
                            ));
                          }
                        };
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        "Book",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
