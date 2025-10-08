import 'dart:async';

import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zego_uikit/zego_uikit.dart';

class Call_screen extends StatefulWidget {
  final AccountModel contact;
  final String roomId;
  const Call_screen({super.key, required this.roomId, required this.contact});

  @override
  State<Call_screen> createState() => _Call_screenState();
}

class _Call_screenState extends State<Call_screen> {
  bool ringing = true;
  Timer? _timer;
  int duration = 0;
  int ringingTime = 0;

  @override
  void initState() {
    super.initState();
    startCall();
  }

  @override
  void dispose() {
    // الخروج من المكالمة
    // ZegoUIKit.instance.leaveRoom();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close_fullscreen_rounded),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              widget.contact.name,
              style: TextStyle(fontSize: context.LargeFont),
            ),
            Text(
              ringing ? 'Ringing...' : Duration(seconds: duration).format,
              style: TextStyle(fontSize: context.SmallFont),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: EdgeInsets.all(10),
        margin: EdgeInsets.only(left: 15, right: 15),
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
              ),
              onPressed: () {
                print(ZegoUIKit.instance.getRoom().id);
              },
              icon: Icon(
                Icons.more_horiz,
                color: Colors.white,
                size: context.IconSize,
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: ZegoUIKit.instance.getLocalUser().camera,
              builder:
                  (context, value, child) => IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                    ),
                    onPressed: null,
                    // () {
                    //   ZegoUIKit.instance.turnCameraOn(!value);
                    // },
                    icon: Icon(
                      value ? Icons.videocam : Icons.videocam_off,
                      color: Colors.grey,
                      size: context.IconSize,
                    ),
                  ),
            ),
            ValueListenableBuilder<ZegoUIKitAudioRoute>(
              valueListenable: ZegoUIKit.instance.getAudioOutputDeviceNotifier(
                FirebaseAuth.instance.currentUser!.uid,
              ),
              builder: (context, route, _) {
                IconData icon;
                switch (route) {
                  case ZegoUIKitAudioRoute.speaker:
                    icon = Icons.volume_up;
                    break;
                  case ZegoUIKitAudioRoute.receiver:
                    icon = Icons.volume_down;
                    break;
                  case ZegoUIKitAudioRoute.bluetooth:
                    icon = Icons.bluetooth_audio;
                    break;
                  case ZegoUIKitAudioRoute.airPlay:
                    icon = Icons.headphones;
                    break;
                  default:
                    icon = Icons.volume_up;
                }

                return IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                  ),

                  icon: Icon(icon, color: Colors.white, size: context.IconSize),
                  onPressed: () {
                    // Toggle speaker on/off
                    final isSpeaker = route != ZegoUIKitAudioRoute.speaker;
                    ZegoUIKit.instance.setAudioOutputToSpeaker(isSpeaker);
                  },
                );
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: ZegoUIKit.instance.getLocalUser().microphone,
              builder:
                  (context, value, child) => IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                    ),
                    onPressed: () {
                      ZegoUIKit.instance.turnMicrophoneOn(
                        !value,
                      ); // تشغيل المايك
                    },
                    icon: Icon(
                      value ? Icons.mic : Icons.mic_off,
                      color: Colors.white,
                      size: context.IconSize,
                    ),
                  ),
            ),
            IconButton(
              style: IconButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                ZegoUIKit.instance.leaveRoom();
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.call_end,
                color: Colors.white,
                size: context.IconSize,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            fit: BoxFit.cover,
            image: AssetImage(
              'assets/${context.isDark ? 'darkTheme' : 'lightTheme'}.jpg',
            ),
          ),
        ),
        child: ZegoAvatar(
          soundLevelSize: Size.infinite,
          avatarSize: Size(context.ScreenHeight / 5, context.ScreenHeight / 5),
          showSoundLevel: true,
          soundLevelColor: Colors.green,
          user: ZegoUIKitUser(
            id: widget.contact.id!,
            name: widget.contact.name,
          ),
          avatarBuilder:
              (context, size, user, extraInfo) => Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.isDark ? Colors.grey.shade800 : Colors.grey,
                    width: 5,
                  ),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: NetworkImage(widget.contact.photo),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  void startCall() {
    Permission.microphone.request();

    _timer = Timer.periodic(Duration(seconds: 1), (c) {
      ringingTime++;

      final users = ZegoUIKit.instance.getAllUsers();

      if (users.length == 2) {
        ringing = false;
        duration++;
      }

      if (ringingTime >= 25 && users.length != 2) {
        ZegoUIKit.instance.leaveRoom();

        if (mounted) {
          Navigator.pop(context);
        }

        _timer?.cancel(); // تأكد من إلغاء التايمر
      }
      if (mounted) setState(() {});
    });

    // تسجيل الدخول للمستخدم
    ZegoUIKit.instance.login(
      FirebaseAuth.instance.currentUser!.uid,
      "User One",
    );
    // تشغيل المايك يدويًا
    ZegoUIKit.instance.turnMicrophoneOn(true);
    ZegoUIKit.instance.setAudioOutputToSpeaker(false);

    // الانضمام إلى المكالمة
    ZegoUIKit.instance.joinRoom(widget.roomId);
  }
}
