import 'package:chat_app/Controoler/auth_controller.dart';
import 'package:chat_app/Screen/email_screen.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';

class SignIn_screen extends StatefulWidget {
  const SignIn_screen({super.key});

  @override
  State<SignIn_screen> createState() => _SignIn_screenState();
}

class _SignIn_screenState extends State<SignIn_screen> {
  TextEditingController phoneController = TextEditingController();
  CountryCode? countryCode;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [PopupMenuButton(itemBuilder: (context) => [])]),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: decorationBoxColor(),
          fixedSize: Size(context.ScreenWidth / 1.1, context.ScreenHeight / 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(8.0),
          ),
        ),
        onPressed: () {
          // AuthController.signINWithPhone(
          //   countryCode!.dialCode! + phoneController.text,
          // );
        },
        child: Text('Next', style: TextStyle(fontSize: context.MiddleFont)),
      ),
      body: Column(
        children: [
          Center(
            child: Text(
              'Enter your phone number',
              style: TextStyle(fontSize: context.LargeFont * 1.1),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.ScreenWidth / 6,
              10,
              context.ScreenWidth / 6,
              10,
            ),
            child: Text(
              textAlign: TextAlign.center,
              'WhatsApp will need to verify your account Carrier charges may apply.',
              style: TextStyle(fontSize: context.MiddleFont),
            ),
          ),
          Container(
            padding: EdgeInsets.all(10),
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(color: decorationBoxColor()),
            child: Column(
              children: [
                CountryCodePicker(
                  onInit: (value) {
                    countryCode = value;
                    print(value);
                  },
                  onChanged: (value) {
                    countryCode = value;
                    setState(() {});
                    print(value);
                  },
                  initialSelection: 'EG',
                  favorite: ['+20', 'EG'],
                  showFlag: false,

                  showOnlyCountryWhenClosed: true,
                  alignLeft: true,
                ),
                Divider(height: 0),
                Row(
                  children: [
                    Text(
                      '    ${countryCode ?? ''}',
                      style: TextStyle(fontSize: context.MiddleFont),
                    ),
                    Expanded(
                      child: Custom_filed(
                        fieldmodel(
                          hinttext: 'Your phone number',
                          enabledBorder: Colors.transparent,
                          controller: phoneController,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () => AuthController.signINWithGoogle(context),
                label: Text('Google'),
                icon: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: AssetImage('assets/google.png'),
                ),
              ),
              TextButton.icon(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Email_screen()),
                    ),
                label: Text('Email'),
                icon: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: AssetImage('assets/email.png'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color decorationBoxColor() {
    return context.isDark ? Colors.grey.shade600 : Colors.grey.shade300;
  }
}
