import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';

class MsgStatus_widget extends StatelessWidget {
  final MessagesModel msg;
  const MsgStatus_widget({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    if (msg.SenderId.isMe && !msg.ReceiverId.isMe) {
      return Icon(
        msg.DeliveredId.usersIsDo(msg.ReceiverId)
            ? Icons.done_all_rounded
            : Icons.check,
        color:
            msg.SeenId.usersIsDo(msg.ReceiverId)
                ? Colors.blue.shade300
                : Colors.grey.shade400,
        size: context.IconSize / 1.1,
      );
    } else {
      return SizedBox();
    }
  }
}
