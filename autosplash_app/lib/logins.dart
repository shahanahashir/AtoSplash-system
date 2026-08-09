import 'dart:convert';
import 'package:autosplash_app/forgotemail.dart';
import 'package:autosplash_app/forgotpass.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autosplash_app/homepage.dart';
import 'package:autosplash_app/register.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


void main(){
  runApp(logins());
}

class logins extends StatelessWidget {
  const logins({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: loginssub(),);
  }
}

class loginssub extends StatefulWidget {
  const loginssub({super.key});

  @override
  State<loginssub> createState() => _loginssubState();
}

class _loginssubState extends State<loginssub> {
  TextEditingController username = TextEditingController(text: "lulu@gmail.com");
  TextEditingController password = TextEditingController(text: "Lulu@123");
  final _formKey = GlobalKey<FormState>();
  bool _isHidden = true;
  void _togglePasswordView() {
    setState(() {
      _isHidden = !_isHidden;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Login"),
        backgroundColor: Colors.blue,
      ),
      body:Center(
        child: SizedBox(width: 350,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 30,),
                TextFormField(
                  controller: username,
                  style: TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    labelText: "Enter your Username",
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
                SizedBox(height: 8,),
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
                      return 'Please enter the password';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 8,),
                SizedBox(
                  width: 350,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          SharedPreferences prefs = await SharedPreferences.getInstance();
                          print("........object");
                          var data = await http.post(Uri.parse("${prefs.getString("url").toString()}/logins_flutter"),
                              body: {
                            "username": username.text,
                            "password": password.text}
                          );
                          var response = json.decode(data.body);
                          if (response['status'] == "Welcome Customer") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Welcome Customer"),
                                duration: Duration(seconds: 3),
                                backgroundColor: Colors.green,
                              )
                            );

                            await prefs.setString('user_id', response['user_id'].toString());
                            await prefs.setString("password", password.text);
                            Navigator.push(context, MaterialPageRoute(builder: (context) => homepagesub()));
                          }
                          else if (response['status'] == "Invalid password or username") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Invalid password or username"),
                                duration: Duration(seconds: 5),
                                backgroundColor: Colors.red,
                              )
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white,),
                      child: Text("Login"),

                  ),

                ),
                SizedBox(height: 8,),
                Row(
                  children: [

                    SizedBox(width: 40,),
                    GestureDetector(
                      onTap: (){
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>registersub()));
                      },
                      child: Text("Register?",style: TextStyle(color: Colors.blue,fontSize: 18),),
                    ),
                    SizedBox(width: 50,),
                    GestureDetector(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>forgotemailsub()));
                      },
                      child: Text("Forget password?",style: TextStyle(color: Colors.blue,fontSize: 18),),
                    ),
                  ],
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
