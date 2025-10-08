import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Screen/contact_screen.dart';
import 'package:chat_app/Screen/newChat_screen.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/appbar_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class Chats_scrren extends StatefulWidget {
  const Chats_scrren({super.key});

  @override
  State<Chats_scrren> createState() => _Chats_scrrenState();
}

class _Chats_scrrenState extends State<Chats_scrren> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: PopupMenuButton(itemBuilder: (context) => []),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseMessaging.instance.getToken().then((token) {
                if (token != null) {
                  // FirestorController.instance.tokenIdentified(token);
                  print('🔑 Initial Token: $token');
                }
              });
            },
            icon: Icon(Icons.camera_alt, size: context.IconSize),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                builder: (context) => NewChat_screen(),
              );
            },
            icon: Icon(Icons.add, size: context.IconSize),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: FirestorController.instance.ChatDocStream(),
        builder: (context, snapshot) {
          if (snapshot.data == null) return SizedBox();
          return CustomScrollView(
            slivers: [
              Appbar_widget(
                title: 'Chats',
                hintText: 'Ask Meta AI Or Search',
                onSubmit: (x) {},
              ),
              SliverList.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  return StreamBuilder(
                    stream: FirestorController.instance.contactDataStream(
                      snapshot.data![index].chatId,
                    ),
                    builder: (context, snapshot1) {
                      if (snapshot1.data == null) return SizedBox();
                      return StreamBuilder(
                        stream: FirestorController.instance.chatMessagesStream(
                          snapshot1.data!.id!,
                        ),
                        builder: (context, snapshot2) {
                          if (snapshot2.data == null) return SizedBox();
                          int unReadMsg = 0;
                          snapshot2.data!.forEach((element) {
                            if (!element.SenderId.isMe &&
                                element.SeenId.every(
                                  (element) => !element['uid'].toString().isMe,
                                ))
                              unReadMsg += 1;
                          });
                          return ListTile(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => Contact_screen(
                                          contactData: snapshot1.data!,
                                        ),
                                  ),
                                ),
                            leading: CachedNetworkImage(
                              imageUrl: snapshot1.data!.photo,
                              height: context.IconSize * 1.9,
                              width: context.IconSize * 1.9,
                              imageBuilder:
                                  (context, imageProvider) => CircleAvatar(
                                    backgroundImage: imageProvider,
                                  ),
                            ),
                            title: Text(snapshot1.data!.name),
                            subtitle: Row(
                              children: [
                                MsgStatus_widget(msg: snapshot2.data!.last),
                                Text(
                                  ' ${snapshot.data![index].LastMessage}'
                                      .shorten(35),
                                  style: TextStyle(fontSize: context.SmallFont),
                                ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment:
                                  unReadMsg > 0
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateTime.fromMillisecondsSinceEpoch(
                                    snapshot2.data!.last.TimeSent,
                                  ).formatDate(showHour: true),
                                  style: TextStyle(
                                    color:
                                        unReadMsg > 0
                                            ? Colors.green.shade400
                                            : context.defaultColor,
                                  ),
                                ),
                                if (unReadMsg > 0)
                                  Container(
                                    padding: EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade400,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$unReadMsg',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: context.SmallFont,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
