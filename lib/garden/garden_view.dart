import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flame/game.dart';
import 'garden_game.dart';

class GardenView extends StatelessWidget {
  final String uid;

  const GardenView({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Garden'),
        backgroundColor: const Color.fromARGB(255, 252, 241, 212),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Something went wrong: ${snapshot.error}'),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
          
          final int trees = data['trees'] ?? 0;    
          final int flowers = data['flowers'] ?? 0;

          if (flowers == 0 && trees == 0) {
            return Container(
              color: const Color.fromARGB(255, 158, 191, 159),
              child: const Center(
                child: Text(
                  "Your garden is empty!\nUpload meals to grow your garden.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),
            );
          }
          
          return GameWidget(
            game: GardenGame(flowerCount: flowers, treeCount: trees),
          );
        },
      ),
    );
  }
}