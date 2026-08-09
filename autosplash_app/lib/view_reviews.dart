import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
// step 1
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'worker_add_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// step 1 end

void main(){
  runApp(view_reviews());
}


class view_reviews extends StatelessWidget {
  const view_reviews({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: view_reviewssub(),);
  }
}


class view_reviewssub extends StatefulWidget {
  const view_reviewssub({super.key});

  @override
  State<view_reviewssub> createState() => _view_reviewssubState();
}

class _view_reviewssubState extends State<view_reviewssub> {
  // step2
  Future<List<Joke>> _getJokes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/view_review_flutter/${prefs.getString("service_id").toString()}"),);

    var jsonData = json.decode(data.body);
    print(jsonData);
    List<Joke> jokes = [];
    for (var joke in jsonData["data"]) {
      // print(joke);
      Joke newJoke = Joke(
        joke["id"].toString(),
        joke["name"].toString(),
        joke["email"].toString(),
        joke["phone"].toString(),
        joke["rating"].toString(),
        joke["review"].toString(),
        joke["review_date"].toString(),
      );
      jokes.add(newJoke);
    }
    return jokes;
  }

  // step2 end
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Reviews"),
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
                            _buildRow("Name:", i.name.toString()),
                            _buildRow("Email:", i.email.toString()),
                            _buildRow("Phone:", i.phone.toString()),
                            _buildRow("Rating:", i.rating.toString()),
                            if(i.rating == "1")...[
                              _buildRow("Review:", "★☆☆☆☆"),

                            ],
                            if(i.rating == "2")...[
                              _buildRow("Review:", "★★☆☆☆"),

                            ],
                            if(i.rating == "3")...[
                              _buildRow("Review:", "★★★☆☆"),

                            ],
                            if(i.rating == "4")...[
                              _buildRow("Review:", "★★★★☆"),

                            ],
                            if(i.rating == "5")...[
                              _buildRow("Review:", "★★★★★"),

                            ],
                            _buildRow("Review Date:", i.review_date.toString()),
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
//   ste4 end
}
class Joke {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String rating;
  final String review;
  final String review_date;




  Joke(this.id, this.name, this.email, this.phone, this.rating, this.review, this.review_date);
//  print("hiiiii");
}
