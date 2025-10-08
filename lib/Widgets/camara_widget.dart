import 'dart:io';

import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Controoler/storage_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Camara_widget extends StatefulWidget {
  final List<File> images;
  final AccountModel contactData;
  const Camara_widget({
    super.key,
    required this.images,
    required this.contactData,
  });

  @override
  State<Camara_widget> createState() => _Camara_widgetState();
}

class _Camara_widgetState extends State<Camara_widget> {
  PageController pageController = PageController();
  TextEditingController captionController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 35),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: IconButton(
                onPressed: () {},
                style: IconButton.styleFrom(backgroundColor: Colors.black),
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: context.IconSize,
                ),
              ),
            ),
          ),
          Container(
            width: context.ScreenWidth / 1.2,
            margin: EdgeInsets.only(bottom: 35),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(55),
            ),
            child: Custom_filed(
              fieldmodel(
                hinttext: 'Add a Caption..',
                controller: captionController,
                icon: IconButton(
                  onPressed: () => pickImage(),
                  icon: Icon(Icons.camera_alt_outlined, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {},
              child: Text(
                widget.contactData.name,
                style: TextStyle(color: Colors.white),
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: Colors.green.shade400,
              ),
              onPressed: () {
                List<String> imagesUrl = [];
                widget.images.forEach((element) async {
                  String url = await StorageController.upload(element);
                  imagesUrl.add(url);
                  if (imagesUrl.length == widget.images.length) {
                    FirestorController.instance.sendMessage(
                      msg: MessagesModel(
                        messageId: '',
                        SeenId: [],
                        DeliveredId: [],
                        SenderId: FirebaseAuth.instance.currentUser!.uid,
                        ReceiverId: widget.contactData.id!,
                        Text: captionController.text,
                        Media: imagesUrl,
                        TimeSent: DateTime.now().millisecondsSinceEpoch,
                        Type: 'Media',
                      ),
                      reciver: widget.contactData,
                    );
                    Navigator.pop(context);
                  }
                });
              },
              icon: Icon(Icons.send, color: Colors.black),
            ),
          ],
        ),
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: widget.images.length,
            onPageChanged: (value) => setState(() {}),
            itemBuilder:
                (context, index) =>
                    Image.file(widget.images[index], fit: BoxFit.cover),
          ),
          Container(
            height: context.IconSize * 2.5,
            margin: EdgeInsets.only(bottom: context.ScreenHeight / 12),
            child: ListView.builder(
              itemCount: widget.images.length,
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemBuilder:
                  (context, index) => Stack(
                    alignment: Alignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => pageController.jumpToPage(index),
                        child: Image.file(widget.images[index]),
                      ),
                      if (index == pageController.page!.round() &&
                          widget.images.length > 1)
                        IconButton(
                          onPressed: () {
                            widget.images.removeAt(index);
                            setState(() {});
                          },
                          icon: Icon(Icons.delete_forever_outlined),
                          color: Colors.white,
                        ),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void pickImage() async {
    XFile? pickedImage = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );

    if (pickedImage != null) {
      File file = File(pickedImage.path);
      widget.images.add(file);

      setState(() {});
    }
  }
}
