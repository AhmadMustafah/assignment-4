

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';


class LoginScreen extends StatefulWidget{

  LoginScreen({super.key});
  @override
  State<LoginScreen> createState() {
    return _LoginScreenState();
  }
}
class _LoginScreenState extends State<LoginScreen>{
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool register = false;
  Future<void> login(BuildContext context)async{
    try{
    await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailCtrl.text, password: passCtrl.text);
   
    } on FirebaseAuthException catch (e){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Authentication Failed")));
    }
  }
  Future<void> registration(BuildContext context)async{
    try{
    await FirebaseAuth.instance.createUserWithEmailAndPassword(email: emailCtrl.text, password: passCtrl.text);
   
    } on FirebaseAuthException catch (e){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Registration Failed")));
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(register?"Register Screen":"Login Screen"),),
        body: Column(  
          children: [
            TextField(controller: emailCtrl,decoration: InputDecoration(label: Text("Email")),),
            TextField(controller: passCtrl,obscureText: true,decoration: InputDecoration(label: Text("Password")),),
            ElevatedButton(onPressed: register? () {registration(context);}:() {login(context);}, child: Text(register?"Register":"Login")),
            GestureDetector(onTap: () {
              setState(() {
                register = !register;
              });
            },child: Text(register?"Already have an account? Sign in":"Dont have an account? Sign up"),) 
          ],
        ),
      );
    
  }
}