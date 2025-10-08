import 'package:chat_app/Controoler/auth_controller.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:flutter/material.dart';

class Email_screen extends StatefulWidget {
  const Email_screen({super.key});

  @override
  State<Email_screen> createState() => _Email_screenState();
}

class _Email_screenState extends State<Email_screen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.only(left: 15, right: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                maxRadius: context.IconSize * 1.8,
                minRadius: context.IconSize * 1.8,
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage('assets/splash.png'),
              ),
            ),
            Center(
              child: Text(
                'Sign in with Email',
                style: TextStyle(fontSize: context.LargeFont),
              ),
            ),
            Text('\n\nEmail', style: TextStyle(fontSize: context.MiddleFont)),
            Custom_filed(
              fieldmodel(
                controller: emailController,
                texttype: TextInputType.emailAddress,
                actiontype: TextInputAction.next,
              ),
            ),
            Text(
              '\n\nPassword',
              style: TextStyle(fontSize: context.MiddleFont),
            ),
            Custom_filed(
              fieldmodel(
                controller: passwordController,
                texttype: TextInputType.visiblePassword,
                issecure: true,
                fieldtype: Fieldtype.password,
                actiontype: TextInputAction.done,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 25),
              child: TextButton(
                style: TextButton.styleFrom(
                  fixedSize: Size(
                    context.ScreenWidth / 1.1,
                    context.ScreenHeight / 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(8.0),
                  ),
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  AuthController.signInWithEmail(
                    emailController,
                    passwordController,
                    context,
                  );
                },
                child: Text(
                  'Log In',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.MiddleFont,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
