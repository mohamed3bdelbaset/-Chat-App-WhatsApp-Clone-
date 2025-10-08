import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/msgDecoration_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:chat_app/Widgets/video_widget.dart';
import 'package:flutter/material.dart';

class Media_widget extends StatefulWidget {
  final MessagesModel message;
  const Media_widget({super.key, required this.message});

  @override
  State<Media_widget> createState() => _Media_widgetState();
}

class _Media_widgetState extends State<Media_widget> {
  @override
  Widget build(BuildContext context) {
    return MessageDecoration(
      message: widget.message,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (widget.message.Type == 'Video')
            Video_widget(videoUrl: widget.message.Text)
          else
            CachedNetworkImage(
              imageUrl: widget.message.Text,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) => Icon(Icons.error),
              imageBuilder:
                  (context, imageProvider) => Image(image: imageProvider),
            ),

          if (widget.message.Text != '')
            Text(
              widget.message.Text,
              textDirection:
                  widget.message.Text.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
              style: TextStyle(fontSize: context.MiddleFont),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  widget.message.TimeSent.formatDateTime + ' ',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: context.SmallFont,
                  ),
                ),
                MsgStatus_widget(msg: widget.message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
