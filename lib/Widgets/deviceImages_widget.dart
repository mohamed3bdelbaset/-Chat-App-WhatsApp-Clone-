import 'dart:io';

import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Controoler/storage_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:chat_app/Widgets/selected_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';

class DeviceImages_widget extends StatefulWidget {
  final AccountModel contactData;
  const DeviceImages_widget({super.key, required this.contactData});

  @override
  State<DeviceImages_widget> createState() => _DeviceImages_widgetState();
}

class _DeviceImages_widgetState extends State<DeviceImages_widget> {
  List<AssetEntity> _images = [];
  List<File> selectedImages = [];
  TextEditingController captionController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _loadImages();
    PhotoManager.addChangeCallback(_onGalleryChanged);
  }

  void _onGalleryChanged([MethodCall? call]) {
    _loadImages();
  }

  @override
  void dispose() {
    PhotoManager.removeChangeCallback(_onGalleryChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
        height: context.ScreenHeight / 15,
        width: context.ScreenWidth,
        padding: EdgeInsets.all(10),
        color: context.isDark ? Color(0xff181816) : Color(0xffeeede9),
        alignment: Alignment.centerRight,
        child: Row(
          children: [
            Expanded(
              child: Custom_filed(
                fieldmodel(
                  hinttext: 'Add a Caption',
                  actiontype: TextInputAction.done,
                  controller: captionController,
                ),
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                List<String> imagesUrl = [];
                selectedImages.forEach((element) async {
                  String url = await StorageController.upload(element);
                  imagesUrl.add(url);
                  if (imagesUrl.length == selectedImages.length) {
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
              icon: Icon(Icons.send, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
      body: GridView.builder(
        itemCount: _images.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 3,
          crossAxisSpacing: 3,
        ),
        itemBuilder: (_, index) {
          return selected_widget(
            images: _images,
            index: index,
            selectedImages: selectedImages,
          );
        },
      ),
    );
  }

  Future<void> _loadImages() async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (permission.isAuth) {
      List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.all,
      );
      List<AssetEntity> media = await albums[0].getAssetListPaged(
        page: 0,
        size: 100,
      );

      setState(() {
        _images = media;
      });
    } else {
      PhotoManager.openSetting();
    }
  }
}
