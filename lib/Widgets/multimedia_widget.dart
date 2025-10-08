import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/values_controller.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/States/values_states.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/msgDecoration_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:chat_app/Widgets/video_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MultiMedia_widget extends StatefulWidget {
  final MessagesModel msg;
  const MultiMedia_widget({super.key, required this.msg});

  @override
  State<MultiMedia_widget> createState() => _MultiMedia_widgetState();
}

class _MultiMedia_widgetState extends State<MultiMedia_widget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocBuilder<ValuesController, ValuesStates>(
          builder: (context, state) {
            if (state is changeValueState && state.messages.isEmpty)
              return Directionality(
                textDirection: TextDirection.rtl,
                child: IconButton(
                  onPressed: () {},
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade300,
                  ),
                  icon: Icon(Icons.reply_sharp),
                ),
              );
            return SizedBox();
          },
        ),
        MessageDecoration(
          message: widget.msg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height:
                    widget.msg.Media!.length == 1
                        ? null
                        : context.ScreenHeight / 3.2,
                child: handelImages(widget.msg.Media!),
              ),
              if (widget.msg.Text != '')
                Text(
                  widget.msg.Text,
                  textDirection:
                      widget.msg.Text.isRtl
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
                      widget.msg.TimeSent.formatDateTime + ' ',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: context.SmallFont,
                      ),
                    ),
                    MsgStatus_widget(msg: widget.msg),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget handelImages(List img) {
    if (img.length == 1) {
      if (img.first.contains('mp4'))
        return Video_widget(videoUrl: img.first);
      else
        return CachedNetworkImage(
          imageUrl: img.first,
          placeholder: (context, url) => CircularProgressIndicator(),
          errorWidget: (context, url, error) => Icon(Icons.error),
          imageBuilder:
              (context, imageProvider) =>
                  Image(image: imageProvider, fit: BoxFit.cover),
        );
    } else if (img.length == 2)
      return Row(
        children: [for (String url in img) imageWidget(url, fit: true)],
      );
    else if (img.length == 3)
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(children: [imageWidget(img[0]), imageWidget(img[1])]),
          imageWidget(img[2], fit: true),
        ],
      );
    else
      return Row(
        children: [
          Column(children: [imageWidget(img[0]), imageWidget(img[1])]),
          Column(
            children: [
              imageWidget(img[2]),
              Stack(
                alignment: Alignment.center,
                children: [
                  imageWidget(img[3]),
                  if (img.length > 4)
                    Container(
                      height: 135,
                      width: 135,
                      color: Colors.black45,
                      alignment: Alignment.center,
                      child: Text(
                        '+${img.length - 4}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      );
  }

  Container imageWidget(String url, {bool fit = false}) {
    return Container(
      height: fit ? context.ScreenWidth / 3.1 * 2 : context.ScreenWidth / 3.1,
      width: context.ScreenWidth / 3.1,
      margin: EdgeInsets.only(left: 2, bottom: 2),
      child:
          url.contains('mp4')
              ? Video_widget(videoUrl: url, isMedia: true)
              : CachedNetworkImage(
                imageUrl: url,
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
                imageBuilder:
                    (context, imageProvider) =>
                        Image(image: imageProvider, fit: BoxFit.cover),
              ),
    );
  }
}
