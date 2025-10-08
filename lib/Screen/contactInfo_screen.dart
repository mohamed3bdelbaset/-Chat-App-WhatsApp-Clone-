import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Screen/chatFile_screen.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';

class ContactInfo_screen extends StatefulWidget {
  final AccountModel contactData;
  const ContactInfo_screen({super.key, required this.contactData});

  @override
  State<ContactInfo_screen> createState() => _ContactInfo_screenState();
}

class _ContactInfo_screenState extends State<ContactInfo_screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Contact Info',
          style: TextStyle(fontSize: context.LargeFont),
        ),
      ),
      body: ListView(
        children: [
          Center(
            child: CircleAvatar(
              maxRadius: context.IconSize * 2.4,
              minRadius: context.IconSize * 2.4,
              backgroundImage: NetworkImage(widget.contactData.photo),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              widget.contactData.name,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: context.LargeFont * 1.1),
            ),
          ),
          Text(
            widget.contactData.phone,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: context.MiddleFont),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!widget.contactData.id!.isMe) ...{
                boxShape(
                  verpad: context.ScreenWidth / 20,
                  child: TextButton(
                    onPressed: () {},
                    child: Column(
                      children: [
                        Icon(
                          Icons.call_outlined,
                          color: Colors.green,
                          size: context.IconSize,
                        ),
                        Text(
                          'Audio',
                          style: TextStyle(
                            color: context.defaultColor,
                            fontSize: context.MiddleFont,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                boxShape(
                  verpad: context.ScreenWidth / 20,
                  child: TextButton(
                    onPressed: () {},
                    child: Column(
                      children: [
                        Icon(
                          Icons.videocam_outlined,
                          color: Colors.green,
                          size: context.IconSize,
                        ),
                        Text(
                          'Video',
                          style: TextStyle(
                            color: context.defaultColor,
                            fontSize: context.MiddleFont,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              } else ...{
                boxShape(
                  verpad: context.ScreenWidth / 8,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Column(
                      children: [
                        Icon(
                          Icons.messenger_outline_sharp,
                          color: Colors.green,
                          size: context.IconSize,
                        ),
                        Text(
                          'Message',
                          style: TextStyle(
                            color: context.defaultColor,
                            fontSize: context.MiddleFont,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              },
              boxShape(
                verpad:
                    widget.contactData.id!.isMe
                        ? context.ScreenWidth / 8
                        : context.ScreenWidth / 20,
                child: TextButton(
                  onPressed: () {},
                  child: Column(
                    children: [
                      Icon(
                        Icons.search,
                        color: Colors.green,
                        size: context.IconSize,
                      ),
                      Text(
                        'Search',
                        style: TextStyle(
                          color: context.defaultColor,
                          fontSize: context.MiddleFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (widget.contactData.about != '')
            boxShape(
              child: ListTile(
                title: Text(
                  widget.contactData.about,
                  style: TextStyle(fontSize: context.MiddleFont * 1.1),
                ),
              ),
            ),
          boxShape(
            child: Column(
              children: [
                ListTile(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ChatFiles_screen(
                                contactData: widget.contactData,
                              ),
                        ),
                      ),
                  leading: Icon(Icons.photo_outlined, size: context.IconSize),
                  title: Text(
                    'Media, Links and docs',
                    style: TextStyle(fontSize: context.MiddleFont),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: context.IconSize / 1.4,
                  ),
                ),
                Divider(height: 0, color: Colors.grey.shade400, thickness: 0.2),
                ListTile(
                  leading: Icon(Icons.star_border, size: context.IconSize),
                  title: Text(
                    'Starred',
                    style: TextStyle(fontSize: context.MiddleFont),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: context.IconSize / 1.4,
                  ),
                ),
              ],
            ),
          ),
          boxShape(
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    'Shared Contact',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: context.MiddleFont,
                    ),
                  ),
                ),
                Divider(height: 0, color: Colors.grey.shade400, thickness: 0.2),
                ListTile(
                  title: Text(
                    'Add To Favorites',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: context.MiddleFont,
                    ),
                  ),
                ),
                Divider(height: 0, color: Colors.grey.shade400, thickness: 0.2),
                ListTile(
                  title: Text(
                    'Clear Chat',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: context.MiddleFont,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!widget.contactData.id!.isMe)
            boxShape(
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Block ${widget.contactData.name}',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: context.MiddleFont,
                      ),
                    ),
                  ),
                  Divider(
                    height: 0,
                    color: Colors.grey.shade400,
                    thickness: 0.2,
                  ),
                  ListTile(
                    title: Text(
                      'Report ${widget.contactData.name}',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: context.MiddleFont,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Container boxShape({required Widget child, double verpad = 0.0}) {
    Color boxColor =
        context.isDark ? Colors.grey.shade900 : Colors.black12.withAlpha(5);
    return Container(
      margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
      padding: EdgeInsets.fromLTRB(verpad, 5, verpad, 5),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: child,
    );
  }
}
