import 'package:chat_app/Screen/profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController {
  static Future signINWithPhone(String phoneNumber) async {
    FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (phoneAuthCredential) async {
        await FirebaseAuth.instance.signInWithCredential(phoneAuthCredential);
      },
      verificationFailed: (error) {},
      codeSent: (verificationId, forceResendingToken) {},
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  static Future<UserCredential?> signINWithGoogle(BuildContext context) async {
    try {
      GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
      final GoogleSignInAuthentication gAuth = await gUser!.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );
      UserCredential user = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      if (user.user != null)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Profile_screen()),
        );
      return user;
    } on FirebaseAuthException catch (e) {
      print('Failed with error code: ${e.code}');
    } catch (e) {
      print(e);
    }
    return null;
  }

  static Future<UserCredential?> signInWithEmail(
    TextEditingController email,
    TextEditingController password,
    BuildContext context,
  ) async {
    try {
      UserCredential user = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: 'mohamed3bdelbaset@icloud.com',
            password: 'medoabdo2012',
          );
      if (user.user != null)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Profile_screen()),
        );
      return user;
    } on FirebaseAuthException catch (e) {
      print(e.code);
      if (e.code == 'email-already-in-use') {
        UserCredential user = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: 'mohamed3bdelbaset@icloud.com',
              password: 'medoabdo2012',
            );
        if (user.user != null) {
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Profile_screen()),
          );
        }
        return user;
      }
    } catch (e) {
      print(e);
    }
    return null;
  }
}
