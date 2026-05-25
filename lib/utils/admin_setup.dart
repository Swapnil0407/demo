/// Admin Setup Helper - Bootstrap admin account
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AdminSetup {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create admin account for burungaleswapnil0407@gmail.com
  static Future<Map<String, dynamic>> setupAdminAccount() async {
    try {
      // Admin credentials
      const email = 'burungaleswapnil0407@gmail.com';
      const password = 'Smb@9890';
      const name = 'Swapnil Burungale';

      // Step 1: Check if user already exists in Auth
      User? user;
      try {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        user = credential.user;
      } catch (e) {
        // User doesn't exist, create it
        try {
          final credential = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          user = credential.user;
          await user?.updateDisplayName(name);
        } catch (createError) {
          return {
            'success': false,
            'message': 'Failed to create auth user: $createError',
          };
        }
      }

      if (user == null) {
        return {
          'success': false,
          'message': 'User authentication failed',
        };
      }

      // Step 2: Create/Update Firestore document with admin role
      final adminUser = UserModel(
        uid: user.uid,
        name: name,
        email: email,
        role: 'admin', // Set as admin
        photoUrl: user.photoURL,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(adminUser.toMap(), SetOptions(merge: true));

      return {
        'success': true,
        'message': 'Admin account created successfully!',
        'uid': user.uid,
        'email': email,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Setup failed: $e',
      };
    }
  }

  /// Make any existing user an admin by email
  static Future<Map<String, dynamic>> makeUserAdmin(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {
          'success': false,
          'message': 'User with email $email not found',
        };
      }

      final doc = querySnapshot.docs.first;
      await doc.reference.update({
        'role': 'admin',
        'updatedAt': Timestamp.now(),
      });

      return {
        'success': true,
        'message': 'User $email is now an admin!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update user: $e',
      };
    }
  }
}
