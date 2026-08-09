import 'dart:convert';

import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


void main(){
  runApp(changepassword());
}

class changepassword extends StatelessWidget {
  const changepassword({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: changepasswordsub(),);
  }
}

class changepasswordsub extends StatefulWidget {
  const changepasswordsub({super.key});

  @override
  State<changepasswordsub> createState() => _changepasswordsubState();
}

class _changepasswordsubState extends State<changepasswordsub> {
  TextEditingController currentpassword = TextEditingController();
  TextEditingController newpassword = TextEditingController();
  TextEditingController confirmpassword = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isHidden1 = true;
  bool _isHidden2 = true;
  bool _isHidden3 = true;

  void _togglePasswordView() {
    setState(() {
      _isHidden1 = !_isHidden1;
    });
  }
  void _togglePasswordView2() {
    setState(() {
      _isHidden2 = !_isHidden2;
    });
  }
  void _togglePasswordView3() {
    setState(() {
      _isHidden3 = !_isHidden3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Change Password"),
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
                SizedBox(height: 20,),
                TextFormField(
                  controller: currentpassword,
                  style: TextStyle(color: Colors.black),
                  obscureText: _isHidden1,
                  decoration: InputDecoration(
                    labelText: "Enter your password",
                    border: OutlineInputBorder(),

                    suffixIcon: GestureDetector(
                      onTap: _togglePasswordView,
                      child: Icon(
                        _isHidden1 ? Icons.visibility : Icons.visibility_off, // Add this line
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter current password';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20,),
                TextFormField(
                  controller: newpassword,
                  style: TextStyle(color: Colors.black),
                  obscureText: _isHidden2,
                  decoration: InputDecoration(
                    labelText: "Enter your password",
                    border: OutlineInputBorder(),

                    suffixIcon: GestureDetector(
                      onTap: _togglePasswordView2,
                      child: Icon(
                        _isHidden2 ? Icons.visibility : Icons.visibility_off, // Add this line
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please a new password';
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
                SizedBox(height: 20,),
                TextFormField(
                  controller: confirmpassword,
                  style: TextStyle(color: Colors.black),
                  obscureText: _isHidden3,
                  decoration: InputDecoration(
                    labelText: "Enter your password",
                    border: OutlineInputBorder(),

                    suffixIcon: GestureDetector(
                      onTap: _togglePasswordView3,
                      child: Icon(
                        _isHidden3 ? Icons.visibility : Icons.visibility_off, // Add this line
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter same password';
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
                SizedBox(height: 20,),
                SizedBox(
                  width: 350,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: () async {
                        SharedPreferences prefs = await SharedPreferences.getInstance();
                        if (_formKey.currentState!.validate()) {
                          print("${prefs.getString("password").toString()}");
                          if(currentpassword.text == await prefs.getString("password").toString()){
                            if(newpassword.text == confirmpassword.text) {
                              var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/change_password_flutter"),
                                  body: {"user_id":prefs.getString("user_id"),"newpassword":newpassword.text}
                              );
                              Navigator.of(context).pushAndRemoveUntil( MaterialPageRoute(
                                  builder: (context) => loginssub()), (Route route) => false,);
                              var response = await json.decode(data.body);
                              if(response['status'] == "Updated Successfully") {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          "Paasword changed successfully"),
                                      duration: Duration(seconds: 2),
                                      backgroundColor: Colors.green,
                                    ));
                              }
                            }
                            else{
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Enter same password please"),
                                duration: Duration(seconds: 2),
                                backgroundColor: Colors.red,
                              ));
                            }
                          }
                          else{
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text("Enter the correct password please"),
                              duration: Duration(seconds: 2),
                              backgroundColor: Colors.red,
                            ));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: Text("Change Password")),
                )
              ],
            ),
            )
          ),
        ),
      ),
    );
  }
}

