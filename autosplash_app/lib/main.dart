import 'package:autosplash_app/logins.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {

  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController input = TextEditingController(text: "10.211.175.92");
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AutoSplash"),
      backgroundColor: Colors.blue,),
      body: Center(
        child: SizedBox(width: 350,
        child: SingleChildScrollView(
          child:Form(
            key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: input,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: "Input",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter IP Address please';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10,),
              SizedBox(
                width: 350,
                height: 50,
                child: ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString("url", "http://${input.text}:8000");
                        Navigator.push(context, MaterialPageRoute(builder: (context) => loginssub()));
                        }
                      },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text("Submit")),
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
