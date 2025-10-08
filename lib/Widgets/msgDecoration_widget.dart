import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';

class MessageDecoration extends StatelessWidget {
  final MessagesModel message;
  final Widget child;
  final bool customWidth;
  final bool enable;
  const MessageDecoration({
    super.key,
    required this.message,
    required this.child,
    this.customWidth = false,
    this.enable = true,
  });

  @override
  Widget build(BuildContext context) {
    bool isMe =
        message.RepliedText != null
            ? message.RepliedText!['Uid'].toString().isMe
            : false;
    if (enable) {
      return Container(
        margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
        constraints: BoxConstraints(
          maxWidth:
              customWidth
                  ? context.ScreenHeight / 5
                  : context.ScreenWidth * 0.72,
        ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (message.RepliedText != null)
              Container(
                margin: EdgeInsets.only(bottom: 8.0),
                padding: EdgeInsets.all(5.0),
                decoration: BoxDecoration(color: Colors.black12.withAlpha(15)),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VerticalDivider(
                        color: isMe ? Colors.green : Colors.red,
                        thickness: 3,
                        width: 0,
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          StreamBuilder(
                            stream: FirestorController.instance
                                .customProfileFieldStream(
                                  message.RepliedText!['Uid'],
                                ),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return SizedBox();
                              return Text(
                                '  ${message.RepliedText!['Uid'].toString().isMe ? 'You' : snapshot.data!.name}',
                                style: TextStyle(
                                  color: isMe ? Colors.green : Colors.red,
                                ),
                              );
                            },
                          ),
                          Text(
                            '  ${message.RepliedText!['Type'] == 'Text' ? message.RepliedText!['Value'] : message.RepliedText!['Type']}',
                          ),
                        ],
                      ),
                      Spacer(),
                      if (message.RepliedText!['Type'] == '📷 Image')
                        CachedNetworkImage(
                          height: 50,
                          width: 50,
                          imageUrl: message.RepliedText!['Value'],
                        ),
                    ],
                  ),
                ),
              ),
            child,
          ],
        ),
      );
    } else {
      return child;
    }
  }
}
