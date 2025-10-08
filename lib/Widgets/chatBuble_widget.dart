import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/msgDecoration_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:chat_app/Widgets/urlFatch_widget.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as url;

class ChatBubble extends StatelessWidget {
  final MessagesModel message;
  const ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return MessageDecoration(
      message: message,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (message.Text.contains('http'))
            UrlFetch_widget(url: message.Text, inChat: true),
          GestureDetector(
            onTap:
                message.Text.contains('http')
                    ? () => url.launchUrl(Uri.parse(message.Text))
                    : null,
            child: Text(
              message.Text,
              textDirection:
                  message.Text.isRtl ? TextDirection.rtl : TextDirection.ltr,
              style: TextStyle(
                color:
                    message.Text.contains('http')
                        ? Colors.lightGreen.shade600
                        : context.defaultColor,
                fontSize: context.MiddleFont,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.TimeSent.formatDateTime + '  ',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: context.SmallFont,
                ),
              ),
              MsgStatus_widget(msg: message),
            ],
          ),
        ],
      ),
    );
  }
}
