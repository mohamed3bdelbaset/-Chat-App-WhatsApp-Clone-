import 'dart:io';

import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Controoler/storage_controller.dart';

import 'package:chat_app/Screen/homepage.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Profile_screen extends StatefulWidget {
  const Profile_screen({super.key});

  @override
  State<Profile_screen> createState() => _Profile_screenState();
}

class _Profile_screenState extends State<Profile_screen> {
  File? filePickerResult;
  String userPhoto = '';
  TextEditingController userName = TextEditingController();
  TextEditingController userAbout = TextEditingController();
  TextEditingController userPhone = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed:
                () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => HomePage()),
                ),
            child: Text(
              'Go To Chat',
              style: TextStyle(fontSize: context.MiddleFont),
            ),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: FirestorController.instance.ProfileFieldStream(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            return Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      maxRadius: context.IconSize * 3,
                      minRadius: context.IconSize * 3,
                      backgroundImage:
                          filePickerResult == null
                              ? NetworkImage(snapshot.data!.photo)
                              : FileImage(File(filePickerResult!.path)),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        XFile? filePicker = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        if (filePicker != null) {
                          filePickerResult = File(filePicker.path);
                          await StorageController.upload(
                            File(filePickerResult!.path),
                          ).then((value) {
                            FirestorController.instance.updateAccountInfo({
                              "PhotoUrl": value,
                            });
                          });
                        }
                        setState(() {});
                      },
                      child: Text(
                        'Edit Photo',
                        style: TextStyle(
                          color: Colors.green.shade600,
                          fontSize: context.MiddleFont * 1.1,
                        ),
                      ),
                    ),
                  ),
                  Text('Name', style: TextStyle(fontSize: context.MiddleFont)),
                  Custom_filed(
                    fieldmodel(
                      hinttext:
                          userName.text == ''
                              ? snapshot.data!.name
                              : userName.text,
                      controller: userName,
                      suffixIcon: doneWidget(
                        userName,
                        snapshot.data!.name,
                        'Name',
                      ),
                      onChange: (v) => setState(() {}),
                    ),
                  ),
                  Text(
                    '\nAbout',
                    style: TextStyle(fontSize: context.MiddleFont),
                  ),
                  Custom_filed(
                    fieldmodel(
                      hinttext:
                          userAbout.text == ''
                              ? snapshot.data!.about
                              : userAbout.text,
                      controller: userAbout,
                      suffixIcon: doneWidget(
                        userAbout,
                        snapshot.data!.about,
                        'About',
                      ),
                      onChange: (v) => setState(() {}),
                    ),
                  ),
                  Text(
                    '\nPhone Number',
                    style: TextStyle(fontSize: context.MiddleFont),
                  ),
                  Custom_filed(
                    fieldmodel(
                      hinttext:
                          userPhone.text == ''
                              ? snapshot.data!.phone
                              : userPhone.text,
                      controller: userPhone,
                      texttype: TextInputType.phone,
                      suffixIcon: doneWidget(
                        userPhone,
                        snapshot.data!.phone,
                        'phoneNumber',
                      ),
                      onChange: (v) => setState(() {}),
                    ),
                  ),
                ],
              ),
            );
          }
          return SizedBox();
        },
      ),
    );
  }

  Widget doneWidget(TextEditingController local, String host, String key) {
    if ((host != local.text) && local.text != '')
      return IconButton(
        onPressed: () {
          FirestorController.instance.updateAccountInfo({key: local.text});
        },
        icon: Icon(Icons.done),
      );
    else
      return SizedBox();
  }
}
