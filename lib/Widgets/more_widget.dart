import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/deviceImages_widget.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class More_widget extends StatefulWidget {
  final AccountModel contact;
  bool moreButtomEnable;

  More_widget({
    super.key,
    required this.contact,
    required this.moreButtomEnable,
  });

  @override
  State<More_widget> createState() => _More_widgetState();
}

class _More_widgetState extends State<More_widget> {
  @override
  Widget build(BuildContext context) {
    return widget.moreButtomEnable
        ? Container(
          height: context.ScreenHeight / 3.8,
          color: context.isDark ? Color(0xff181816) : Color(0xffeeede9),
          padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
          child: GridView(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
            ),
            children: [
              moreItem(Icons.photo_library, 'Photos', Colors.blueAccent),
              moreItem(Icons.camera_alt, 'Camara', context.defaultColor),
              moreItem(Icons.location_on, 'Location', Colors.greenAccent),
              moreItem(Icons.account_circle, 'Contact', context.defaultColor),
              moreItem(Icons.note, 'Documents', Colors.blueGrey),
              moreItem(Icons.poll, 'Poll', Colors.amber),
              moreItem(Icons.event_note_sharp, 'Event', Colors.red),
              moreItem(Icons.image_outlined, 'Image', Colors.blue),
            ],
          ),
        )
        : SizedBox();
  }

  Column moreItem(IconData icon, String title, Color color) {
    return Column(
      children: [
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor:
                context.isDark ? Colors.grey.shade800 : Colors.white,
            padding: EdgeInsets.all(10.0),
          ),
          onPressed: () {
            widget.moreButtomEnable = false;
            setState(() {});
            showModalBottomSheet(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              builder:
                  (context) => SizedBox(
                    height: context.ScreenHeight / 1.6,
                    child: DeviceImages_widget(contactData: widget.contact),
                  ),
            );
          },
          icon: Icon(icon, color: color, size: context.IconSize * 1.2),
        ),
        Text(title, style: TextStyle(fontSize: context.MiddleFont)),
      ],
    );
  }
}
