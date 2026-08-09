import 'package:autosplash_app/booking_status.dart';
import 'package:autosplash_app/chat.dart';
import 'package:autosplash_app/logins.dart';
import 'package:autosplash_app/myprofile.dart';
import 'package:autosplash_app/view_service.dart';
import 'package:flutter/material.dart';
import 'package:autosplash_app/changepassword.dart';
import 'package:shared_preferences/shared_preferences.dart';



void main(){
  runApp(homepage());
}

class homepage extends StatelessWidget {
  const homepage({super.key});



  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: homepagesub(),);
  }
}

class homepagesub extends StatefulWidget {
  const homepagesub({super.key});

  @override
  State<homepagesub> createState() => _homepagesubState();
}

class _homepagesubState extends State<homepagesub> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("AutoSplash"),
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
                onTap: () async {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.remove('userPreference');
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context)=>loginssub()),(Route route) => false,);
                }
            ),
          ],
        ),
      ),
      body: SizedBox(width: 350,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 30,),
                SizedBox(
                  width: 300,
                  height: 80,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.black
                    ),
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>myprofilesub()));
                    },
                    icon: Icon(Icons.person,size: 40,),
                    label: Text("My Profile",style: TextStyle(fontSize: 20),),
                  ),
                ),
                SizedBox(height: 20,),
                SizedBox(
                  width: 300,
                  height: 80,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.black
                    ),
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>view_servicesub()));
                    },
                    icon: Icon(Icons.home_repair_service,size: 40,),
                    label: Text("View Service",style: TextStyle(fontSize: 20),),
                  ),
                ),
                SizedBox(height: 20,),
                SizedBox(
                  width: 300,
                  height: 80,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.black
                    ),
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>MyChatPage(title: "")));
                    },
                    icon: Icon(Icons.home_repair_service,size: 40,),
                    label: Text("Chat with Admin",style: TextStyle(fontSize: 20),),
                  ),
                ),
                SizedBox(height: 20,),
                SizedBox(
                  width: 300,
                  height: 80,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.black
                    ),
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>booking_statussub()));
                    },
                    icon: Icon(Icons.book_online,size: 40,),
                    label: Text("Booking Status",style: TextStyle(fontSize: 20),),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}
