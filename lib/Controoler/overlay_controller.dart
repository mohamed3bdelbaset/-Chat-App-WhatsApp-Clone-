import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';
import 'package:zego_uikit/zego_uikit.dart';

class CallOverlayController extends ChangeNotifier {
  bool _isVisible = false;
  String _name = '';

  bool get isVisible => _isVisible;
  String get name => _name;

  void show(String name) {
    _isVisible = true;
    _name = name;
    notifyListeners();
  }

  void hide() {
    _isVisible = false;
    notifyListeners();
  }

  Material callWidget(BuildContext context) {
    return Material(
      child: Container(
        padding: EdgeInsets.fromLTRB(10, 0, 10, 5),
        color:
            context.isDark
                ? Color(0xff181816)
                : Color(0xffeeede9).withAlpha(155),

        child: SafeArea(
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: ZegoUIKit().getLocalUser().microphone,
                builder:
                    (context, value, child) => IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context).focusColor,
                      ),
                      onPressed: () {
                        ZegoUIKit().turnMicrophoneOn(!value); // تشغيل المايك
                      },
                      icon: Icon(
                        value ? Icons.mic : Icons.mic_off,
                        color: Colors.white,
                        size: context.IconSize,
                      ),
                    ),
              ),
              Text(
                ':📞 $name - Ringing',
                style: TextStyle(
                  color:
                      context.isDark
                          ? Colors.green.shade200
                          : Colors.green.shade900,
                  fontSize: context.MiddleFont,
                ),
              ),

              IconButton(
                style: IconButton.styleFrom(
                  elevation: 3.0,
                  backgroundColor: Theme.of(context).focusColor,
                ),
                icon: Icon(
                  Icons.call_end,
                  color: Colors.red,
                  size: context.IconSize,
                ),
                onPressed: () {
                  ZegoUIKit().leaveRoom();
                  callOverlayController.hide();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final callOverlayController = CallOverlayController();
