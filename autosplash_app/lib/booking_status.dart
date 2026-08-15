import 'package:autosplash_app/RazorpayScreen.dart';
import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:autosplash_app/send_review_rating.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
//step 1
// import 'package:url_launcher/url_launcher.dart';
// import 'worker_add_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

//step 1 end


void main(){
runApp(booking_status());
}

class booking_status extends StatelessWidget {
  const booking_status({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: booking_statussub(),);
  }
}
class booking_statussub extends StatefulWidget {
  const booking_statussub({super.key});

  @override
  State<booking_statussub> createState() => _booking_statussubState();
}

class _booking_statussubState extends State<booking_statussub> {
  final _formKey = GlobalKey<FormState>();

  //step 2
  Future<List<Joke>> _getJokes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/book_status_flutter/${prefs.getString("user_id").toString()}"));

    var jsonData = json.decode(data.body);
    print(jsonData);
    List<Joke> jokes = [];
    for (var joke in jsonData["data"]) {
      print(joke);
      Joke newJoke = Joke(
        joke["id"].toString(),
        joke["service_name"].toString(),
        joke["service_details"].toString(),
        joke["price"].toString(),
        joke["booking_date"].toString(),
        joke["booking_time"].toString(),
        joke["vehicle_name"].toString(),
        joke["vehicle_number"].toString(),
        joke["delivery_option"].toString(),
        joke["total_amount"].toString(),
        joke["latitude"].toString(),
        joke["longitude"].toString(),
        joke["booking_status"].toString(),
        joke["rstatus"].toString(),
        joke["payment_method"].toString(),
      );
      jokes.add(newJoke);
    }
    return jokes;
  }
  //step 2 end

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Booking Status"),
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
      body: Container(
        //step 3
        child: FutureBuilder(
          future: _getJokes(),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            //print("snapshot"+snapshot.toString());
            if (snapshot.data == null) {
              return Container(
                child: Center(
                  child: Text("Loading..."),
                ),
              );
            }
            else {
              return ListView.builder(
                itemCount: snapshot.data.length,
                itemBuilder: (BuildContext context, int index) {
                  var i = snapshot.data![index];
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            SizedBox(height: 10),
                            _buildRow("ID:", i.id.toString()),
                            _buildRow("Service Name:", i.service_name.toString()),
                            _buildRow("Service Details:", i.service_details.toString()),
                            _buildRow("Price:", i.price.toString()),
                            _buildRow("Booking Date:", i.booking_date.toString()),
                            _buildRow("Booking Time:", i.booking_time.toString()),
                            _buildRow("Vehicle Name:", i.vehicle_name.toString()),
                            _buildRow("Vehicle Number:", i.vehicle_number.toString()),
                            _buildRow("Delivery Option:", i.delivery_option.toString()),
                            _buildRow("Total Amount:", i.total_amount.toString()),
                            _buildRow("Latitude:", i.latitude.toString()),
                            _buildRow("Longitude", i.longitude.toString()),
                            _buildRow("Booking Status:", i.booking_status.toString()),
                            if(i.payment_method.toString() == "not paid")...[
                            ElevatedButton(onPressed: () async {
                              SharedPreferences prefs = await SharedPreferences.getInstance();
                              var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/make_payment_flutter"),body:{"bid":i.id,"user_id":prefs.getString("user_id").toString()});
                              prefs.setString("booking_id", i.id);
                              prefs.setString("fee", i.total_amount.toString());
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>RazorpayScreen()));
                            },
                              child: Text("Make Payment")),
                            ],

                            if(i.rstatus.toString() == "0")...[
                              ElevatedButton(onPressed: () async {
                                SharedPreferences prefs = await SharedPreferences.getInstance();
                                prefs.setString("booking_id", i.id);
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>send_review_ratingsub()));
                              }, child: Text("Give Review")),
                            ],
                            if(i.rstatus.toString() == "1")...[
                             Row(
                               children: [
                                 Text("You have already reviewed this booking")
                               ],
                             ),
                            ],

                            // ElevatedButton(onPressed: () async {
                            //   SharedPreferences prefs = await SharedPreferences.getInstance();
                            //   var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/make_payment_flutter"),body:{"bid":i.id,"user_id":prefs.getString("user_id").toString()});
                            //   prefs.setString("booking_id", i.id);
                            //   prefs.setString("fee", i.total_amount.toString());
                            //   Navigator.push(context, MaterialPageRoute(builder: (context)=>RazorpayScreen()));
                            // }, child: Text("Make Payment")),

                          ],
                        ),
                      ),
                    ),
                  );
                },
              );


            }
          },


        ),




      //step 3 end
      ),
    );
  }
  // step 4
  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 5),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
//step 4 end
}

// step 5
class Joke {
  final String id;
  final String service_name;

  final String service_details;
  final String price;
  final String booking_date;
  final String booking_time;
  final String vehicle_name;
  final String vehicle_number;
  final String delivery_option;
  final String total_amount;
  final String latitude;
  final String longitude;
  final String booking_status;
  final String rstatus;
  final String payment_method;




  Joke(this.id, this.service_name, this.service_details, this.price, this.booking_date, this.booking_time, this.vehicle_name, this.vehicle_number, this.delivery_option, this.total_amount, this.latitude, this.longitude, this.booking_status, this.rstatus, this.payment_method);
//  print("hiiiii");
}
//step 5 end