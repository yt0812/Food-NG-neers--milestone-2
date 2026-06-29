import 'package:cloud_firestore/cloud_firestore.dart';

class FlowersAndTrees {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> logMealAndCheckGrowth(String uid) async {
    final DocumentReference userRef = _firestore.collection('users').doc(uid);

    await _firestore.runTransaction((transaction) async {
      DocumentSnapshot userDoc = await transaction.get(userRef);

      // Start with default values of 0 for new users
      int currentStreak = 0;
      int currentFlowers = 0;
      int currentTrees = 0;

      // for existing users
      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        currentStreak = data['streakCount'] ?? 0;
        currentTrees = data['trees'] ?? (currentStreak ~/ 5);
        currentFlowers = data['flowers'] ?? (currentStreak % 5);
      }

      // after sucessfully uploading all 3 meals in a day, flower count increases by 1
      int updatedFlowers = currentFlowers + 1;
      int updatedTrees = currentTrees;

      if (updatedFlowers >= 5) {
        updatedFlowers = 0;
        updatedTrees += 1;
      }

      transaction.set(userRef, {
        'streakCount': currentStreak + 1,
        'flowers': updatedFlowers,
        'trees': updatedTrees,
        'dailyMealCount': 0, // Reset meal cycle
      }, SetOptions(merge: true));
    });
  }
}
