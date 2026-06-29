import 'dart:io'; //to read image file from phone's storage
import 'package:image_picker/image_picker.dart'; //to open phone's gallery
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:thymetoeat/main.dart';


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController(); 
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  File? _selectedImage;
  bool _isLoginMode = true; 

  void _submitAuth() async {
    //fields should not be left blank 
    if (_usernameController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please fill in your User ID and Password"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    try {
      //turning user id into an internal email 
      String stitchedEmail = "${_usernameController.text.trim()}@thymetoeat.com";

      if (_isLoginMode) {
        //to login
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: stitchedEmail,
          password: _passwordController.text.trim(),
        );
      } else {
        //to create a new account
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: stitchedEmail,
          password: _passwordController.text.trim(),
        );
      }

      if (mounted) {
        //to put username in dashboard screen 
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(
            builder: (context) => MyHomePage(username: _usernameController.text.trim()),
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      // Branch 1: Catches specific Firebase server issues
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Authentication failed'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      // Branch 2: Catches device/network issues cleanly
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  //profile picture 
  void _pickProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

//memory cleanup to clear space in the phone's background memory 
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 252, 241, 212),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Welcome to ThymeToEat',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24), 

              //profile picture 
              if (!_isLoginMode) ...[
                GestureDetector(
                  onTap: _pickProfilePicture,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _selectedImage != null ? FileImage(_selectedImage!) : null,
                    child: _selectedImage == null
                      ? const Icon(Icons.add_a_photo, size: 30)
                      : null,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              //userid
              TextField(
                controller: _usernameController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'User ID',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),

              //Password
              TextField(
                controller: _passwordController,
                obscureText: true, //for privacy purposes, texts becomes dots
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),

              // 3. Login Button
              SizedBox(
                width: double.infinity, 
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitAuth,
                  child: Text(_isLoginMode ? 'Login' : 'Create Account', style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12), 

              //login and create account
              TextButton(
                onPressed: () {
                  setState((){
                    _isLoginMode = !_isLoginMode;
                  });
                },
                child: Text(
                  _isLoginMode ? 'Create an account' : 'Login',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}