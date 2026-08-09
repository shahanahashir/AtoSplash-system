import 'package:autosplash_app/booking_status.dart';
import 'package:autosplash_app/changepassword.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;

void main(){
  runApp(send_review_rating());
}
class send_review_rating extends StatelessWidget {
  const send_review_rating({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: send_review_ratingsub(),);
  }
}

class send_review_ratingsub extends StatefulWidget {
  const send_review_ratingsub({super.key});

  @override
  State<send_review_ratingsub> createState() => _send_review_ratingsubState();
}

class _send_review_ratingsubState extends State<send_review_ratingsub> {
  // TextEditingController rating = TextEditingController();
  TextEditingController review = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double value = 3.5;
  double _userRating = 3.0;
  IconData? _selectedIcon;
  TextEditingController _ratingController = TextEditingController();
  bool _isVertical = false;
  int ratings = 0;


  @override
  void initState() {
    super.initState();
    _ratingController = TextEditingController(text: '3.0');
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Give Rating and Reviews"),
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(width: 350,
            child: SingleChildScrollView(
                child:Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20,),
                      RatingBar.builder(
                        initialRating: 2,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemCount: 5,
                        itemBuilder: (context, _) => Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          print("User rated: \$rating");
                          ratings = rating.toInt();
                        },
                      ),
                      SizedBox(height: 20,),
                      TextFormField(
                        controller: review,
                        style: TextStyle(color: Colors.black),
                        maxLines: 3,
                        decoration: InputDecoration(
                            labelText: "Review",
                            border: OutlineInputBorder()
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your review';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20,),
                      SizedBox(
                        width: 350,
                        height: 50,
                        child: ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                SharedPreferences prefs = await SharedPreferences.getInstance();

                                var data = http.post(Uri.parse("${prefs.getString("url").toString()}/send_review_flutter/${prefs.getString("booking_id").toString()}"),body: {"ratings":ratings.toString(),"review":review.text});

                                Navigator.pushReplacement(context, MaterialPageRoute(
                                    builder: (context) => booking_statussub()));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: Text("Send Review")),
                      )
                    ],
                  ),
                )
            ),
          ),
        )
      ),
    );
  }
}