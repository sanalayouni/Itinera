import 'package:flutter/material.dart';
import 'package:itinera/login/sign_up.dart';

class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEAF6FF),
      body: Container(
        margin: EdgeInsets.all(24),
        child: Column(
         mainAxisAlignment:MainAxisAlignment.spaceEvenly,
         children:[
          _header(),
          _inputField(),
          _forgetPassword(),
          _signUp(context),
         ]
        )
      )
    );
  }

  _header() {
    return Column(
      children: [
        Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Enter your credentials to login !!',
          ),
      ],
    );
  }
}


_inputField(){
return Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    TextField(decoration: InputDecoration(
      border:OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Color(0xFF4A90E2)),
        ),
        hintText: 'Username',
        fillColor: Colors.white,
        filled: true,
        prefixIcon:Icon(Icons.person)
      ),
     ),
    SizedBox(height: 10,),
     TextField(decoration: InputDecoration(
      border:OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.deepPurple),
        ),
        hintText: 'Password',
        fillColor: Colors.white,
        filled: true,
        prefixIcon:Icon(Icons.lock)
      ),
     ),
     SizedBox(height: 10,),
     ElevatedButton(
      onPressed: () =>{},//method
      style:ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: StadiumBorder()),
      child: Text(
        'Login',
        style: TextStyle(fontSize: 20, color: Colors.white),
        ),
      ),
  ],
);
}

_forgetPassword(){
  return TextButton(
    onPressed: () =>{},//method
    child: Text(
      'Forget Password?',
      style: TextStyle(color: Color(0xFF4A90E2)),
      ),
    );
}

_signUp(context){
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('Don\'t have an account?'),
      TextButton(
        onPressed: () =>{
          Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SignUpPage(),
      ),
    )
        },//method
        child: Text(
          'Sign Up',
          style: TextStyle(color: Color(0xFF4A90E2)),
          ),
        ),
    ],
  );
}