import 'package:chat_app/Screen/signIn_screen.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';

class Intro_screen extends StatefulWidget {
  const Intro_screen({super.key});

  @override
  State<Intro_screen> createState() => _Intro_screenState();
}

class _Intro_screenState extends State<Intro_screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Image.asset(
              'assets/intro.png',
              color: logoColor(),
              height: context.ScreenHeight / 4,
              width: context.ScreenHeight / 4,
              fit: BoxFit.cover,
            ),
          ),
          Text(
            'Welcome To WhatsApp',
            style: TextStyle(
              fontSize: context.LargeFont * 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.only(
              top: 15,
              left: context.ScreenWidth / 6,
              right: context.ScreenWidth / 6,
              bottom: 15,
            ),
            child: Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: 'Read Our ',
                style: TextStyle(fontSize: context.MiddleFont),
                children: [
                  TextSpan(
                    text: 'Privice Policy',
                    onEnter: (event) {},
                    style: TextStyle(
                      color: logoColor(),
                      fontSize: context.MiddleFont + 1,
                    ),
                  ),
                  TextSpan(
                    text: '. Tap "Agree & continue" to accept the  ',
                    onEnter: (event) {},
                    style: TextStyle(fontSize: context.MiddleFont),
                  ),
                  TextSpan(
                    text: 'Terms of Service',
                    onEnter: (event) {},
                    style: TextStyle(
                      color: logoColor(),
                      fontSize: context.MiddleFont + 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed:
                () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SignIn_screen()),
                ),
            style: TextButton.styleFrom(
              backgroundColor: Colors.green.shade400,
              fixedSize: Size(
                context.ScreenWidth / 1.1,
                context.ScreenHeight / 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadiusGeometry.circular(8.0),
              ),
            ),
            child: Text(
              'Agree & continue',
              style: TextStyle(
                color: Colors.white,
                fontSize: context.MiddleFont,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color logoColor() {
    return context.isDark ? Colors.green.shade300 : Colors.green.shade700;
  }
}
