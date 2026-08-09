import 'package:autosplash_app/book_service.dart';
import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:autosplash_app/view_reviews.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

//step 1
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'worker_add_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

//step 1 end

void main(){
  runApp(view_service());
}
class view_service extends StatelessWidget {
  const view_service({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: view_servicesub(),);
  }
}

class view_servicesub extends StatefulWidget {
  const view_servicesub({super.key});

  @override
  State<view_servicesub> createState() => _view_servicesubState();
}

class _view_servicesubState extends State<view_servicesub> {
  //step 2
  Future<List<Joke>> _getJokes() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
    var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/view_service_flutter"));

    var jsonData = json.decode(data.body);
    print(jsonData);
    List<Joke> jokes = [];
    for (var joke in jsonData["data"]) {
      // print(joke);
      Joke newJoke = Joke(
        joke["id"].toString(),
        joke["service_name"].toString(),
        joke["service_details"].toString(),
        joke["price"].toString(),
        joke["time_duration"].toString(),
        joke["status"].toString(),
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
        title: Text("Available Service"),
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

        child:
        FutureBuilder(
          future: _getJokes(),
          builder: (BuildContext context, AsyncSnapshot snapshot) {
//              print("snapshot"+snapshot.toString());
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
                            _buildRow("Time Duration:", i.time_duration.toString()),
                            _buildRow("Status:", i.status.toString()),
                            Row(
                              children: [
                                ElevatedButton(onPressed: () async {
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  prefs.setString("service_id", i.id);
                                  // var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/view_review_flutter${i.id}"));
                                  Navigator.push(context, MaterialPageRoute(builder: (context)=>view_reviews()));
                                }, child: Text("Review and Rating")),
                                SizedBox(width: 20,),
                                ElevatedButton(onPressed: () async {
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  Navigator.push(context, MaterialPageRoute(builder: (context)=>book_servicesub()));
                                }, child: Text("Book Now"))
                              ],
                            )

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
  final String time_duration;
  final String status;




  Joke(this.id, this.service_name, this.service_details, this.price, this.time_duration, this.status);
//  print("hiiiii");
}
//step 5 end