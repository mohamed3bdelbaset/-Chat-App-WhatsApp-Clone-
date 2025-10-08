import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/msgDecoration_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:flutter/material.dart';

class StickersView_widget extends StatelessWidget {
  final MessagesModel message;
  const StickersView_widget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: MessageDecoration(
        message: message,
        customWidth: true,
        enable: message.RepliedText != null,
        child: Column(
          children: [
            CachedNetworkImage(
              imageUrl: message.Text,
              height: context.ScreenHeight / 6,
              width: context.ScreenHeight / 6,
            ),
            Container(
              margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: context.messageColor(message.SenderId.isMe),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                  bottomLeft:
                      message.SenderId.isMe
                          ? Radius.circular(12)
                          : Radius.circular(0),
                  bottomRight:
                      message.SenderId.isMe
                          ? Radius.circular(0)
                          : Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.TimeSent.formatDateTime + ' ',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: context.SmallFont,
                    ),
                  ),
                  MsgStatus_widget(msg: message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
