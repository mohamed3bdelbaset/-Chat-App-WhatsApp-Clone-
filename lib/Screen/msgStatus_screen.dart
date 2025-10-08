import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/chatBuble_widget.dart';
import 'package:chat_app/Widgets/multimedia_widget.dart';
import 'package:chat_app/Widgets/record_widget.dart';
import 'package:chat_app/Widgets/sticker_widget.dart';
import 'package:flutter/material.dart';

class MsgStatus_screen extends StatelessWidget {
  final MessagesModel msg;
  const MsgStatus_screen({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Message info',
          style: TextStyle(fontSize: context.LargeFont),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 8),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    context.isDark
                        ? Colors.grey.shade900
                        : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                DateTime.fromMillisecondsSinceEpoch(msg.TimeSent).formatDate(),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child:
                msg.Type == 'Record'
                    ? Record_widget(message: msg)
                    : msg.Type == 'Sticker'
                    ? StickersView_widget(message: msg)
                    // : msg.Type == 'Photo' || msg.Type == 'Video'
                    // ? Media_widget(message: msg)
                    : msg.Type == 'Media'
                    ? MultiMedia_widget(msg: msg)
                    : ChatBubble(message: msg),
          ),
          Container(
            margin: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:
                  context.isDark ? Colors.grey.shade800 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              children: [
                if (msg.Type == 'Record')
                  ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.mic,
                      color: Colors.blue,
                      size: context.IconSize,
                    ),
                    title: Text('Played'),
                    trailing: dateInfo(msg.Listen!),
                  ),
                Divider(height: 0, thickness: 0.5, color: Colors.grey),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.done_all_rounded,
                    color: Colors.blue,
                    size: context.IconSize,
                  ),
                  title: Text('Seen'),
                  trailing: dateInfo(msg.SeenId),
                ),
                Divider(height: 0, thickness: 0.5, color: Colors.grey),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.done_all_rounded,
                    color: Colors.grey,
                    size: context.IconSize,
                  ),
                  title: Text('Delivered'),
                  trailing: dateInfo(msg.DeliveredId),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget dateInfo(List list) {
    if (list.isEmpty ||
        list.every((element) => element['uid'] != msg.ReceiverId))
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade600, width: 1),
                color: Colors.transparent, // keep it hollow
              ),
            ),
          ),
        ),
      );
    else
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${DateTime.fromMillisecondsSinceEpoch(list.firstWhere((element) => element['uid'] == msg.ReceiverId)['timestamp']).formatDate()} ',
          ),
          Text(
            '${int.parse(list.firstWhere((element) => element['uid'] == msg.ReceiverId)['timestamp'].toString()).formatDateTime}',
          ),
        ],
      );
  }
}
