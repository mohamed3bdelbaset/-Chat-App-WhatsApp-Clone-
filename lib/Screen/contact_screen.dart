import 'dart:math';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Controoler/notification_controller.dart';
import 'package:chat_app/Controoler/overlay_controller.dart';
import 'package:chat_app/Controoler/values_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Screen/contactInfo_screen.dart';
import 'package:chat_app/Screen/msgStatus_screen.dart';
import 'package:chat_app/States/values_states.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Screen/call_screen.dart';
import 'package:chat_app/Widgets/chatBuble_widget.dart';
// import 'package:chat_app/Widgets/media_widget.dart';
import 'package:chat_app/Widgets/multimedia_widget.dart';
import 'package:chat_app/Widgets/record_widget.dart';
import 'package:chat_app/Widgets/selectMessage_widget.dart';
import 'package:chat_app/Widgets/sendMsgBar_widget.dart';
import 'package:chat_app/Widgets/sticker_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sticky_headers/sticky_headers/widget.dart';
import 'package:zego_uikit/zego_uikit.dart';

class Contact_screen extends StatefulWidget {
  final AccountModel contactData;
  const Contact_screen({super.key, required this.contactData});

  @override
  State<Contact_screen> createState() => _Contact_screenState();
}

class _Contact_screenState extends State<Contact_screen> {
  ValueNotifier<int?> messageSelect = ValueNotifier(null);
  ValueNotifier<bool> isScroling = ValueNotifier(false);
  late ValuesController valuecontroller;
  ValueNotifier<MessagesModel?> RepliedMsg = ValueNotifier(null);
  TextEditingController chatController = TextEditingController();
  final PlayerController playerController = PlayerController();
  ScrollController scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    scrollController.addListener(() {
      isScroling.value =
          scrollController.offset <
          scrollController.position.maxScrollExtent - 80;
    });
    valuecontroller = BlocProvider.of<ValuesController>(context);
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ValuesController, ValuesStates>(
      builder: (context, state) {
        return Scaffold(
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton:
              valuecontroller.selectedMsgs.isEmpty
                  ? SendMsgBar_widget(
                    contactData: widget.contactData,
                    scrollController: scrollController,
                    RepliedMsg: RepliedMsg,
                    isScroling: isScroling,
                  )
                  : null,
          bottomNavigationBar:
              (valuecontroller.selectedMsgs.isNotEmpty)
                  ? Container(
                    height: context.ScreenHeight / 12,
                    color:
                        context.isDark ? Color(0xff181816) : Color(0xffeeede9),
                    padding: EdgeInsets.only(right: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        deleteMsgIcon(),
                        Text(
                          '${valuecontroller.selectedMsgs.length}' +
                              ' Selected',
                        ),
                      ],
                    ),
                  )
                  : null,
          appBar: AppBar(
            automaticallyImplyLeading: valuecontroller.selectedMsgs.isEmpty,
            backgroundColor:
                context.isDark
                    ? Color(0xff181816)
                    : Color(0xffeeede9).withAlpha(155),

            surfaceTintColor: Colors.transparent,
            title: GestureDetector(
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ContactInfo_screen(
                            contactData: widget.contactData,
                          ),
                    ),
                  ),
              child: Row(
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.contactData.photo,
                    imageBuilder:
                        (context, imageProvider) => CircleAvatar(
                          backgroundImage: imageProvider,
                          maxRadius: context.IconSize / 1.2,
                          minRadius: context.IconSize / 1.2,
                        ),
                  ),
                  Text(
                    '    ' + widget.contactData.name,
                    style: TextStyle(fontSize: context.MiddleFont * 1.1),
                  ),
                ],
              ),
            ),
            actions: [
              if (valuecontroller.selectedMsgs.isEmpty) ...{
                if (!widget.contactData.id!.isMe) ...{
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.videocam_outlined, size: context.IconSize),
                  ),
                  IconButton(
                    onPressed: () async {
                      callOverlayController.hide();
                      String roomId = _generateId();
                      AccountModel caller =
                          await FirestorController.instance
                              .contactDataStream(
                                FirebaseAuth.instance.currentUser!.uid,
                              )
                              .first;
                      print(roomId.hashCode);
                      NotificationController.instance
                          .sendCallNotification(
                            widget.contactData.token,
                            caller,
                            roomId,
                          )
                          .then((value) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => Call_screen(
                                      contact: widget.contactData,
                                      roomId: roomId,
                                    ),
                              ),
                            ).then((value) {
                              if (ZegoUIKit().getRoom().id != '')
                                callOverlayController.show(
                                  widget.contactData.name,
                                );
                            });
                          });
                    },
                    icon: Icon(Icons.call_outlined, size: context.IconSize),
                  ),
                },
              } else
                TextButton(
                  onPressed: () {
                    valuecontroller.clearAllValue();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: context.defaultColor,
                      fontSize: context.MiddleFont,
                    ),
                  ),
                ),
            ],
          ),
          body: GestureDetector(
            onTap: () {
              messageSelect.value = null;
            },
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: AssetImage(
                    'assets/${context.isDark ? 'darkTheme' : 'lightTheme'}.jpg',
                  ),
                ),
              ),
              child: StreamBuilder(
                stream: FirestorController.instance.chatMessagesStream(
                  widget.contactData.id!,
                  inChat: true,
                ),
                builder: (context, snapshot) {
                  if (snapshot.data == null) return SizedBox();

                  SchedulerBinding.instance.addPostFrameCallback((_) {
                    if (!isScroling.value &&
                        valuecontroller.selectedMsgs.isEmpty)
                      scrollController.animateTo(
                        scrollController.position.maxScrollExtent * 200,
                        curve: Curves.bounceInOut,
                        duration: Duration(milliseconds: 100),
                      );
                  });

                  return ListView.builder(
                    controller: scrollController,
                    itemCount: snapshot.data!.length,
                    padding: EdgeInsets.only(bottom: context.ScreenHeight / 6),
                    itemBuilder: (context, index) {
                      final current = snapshot.data![index];
                      final previous =
                          index > 0 ? snapshot.data![index - 1] : null;
                      final showHeader = isNewDate(current, previous);

                      MessagesModel msg = snapshot.data![index];
                      if (showHeader)
                        return StickyHeader(
                          content: messageWidget(msg, index),
                          header: Center(
                            child: Container(
                              margin: EdgeInsets.only(top: 8),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    context.isDark
                                        ? Colors.grey.shade900
                                        : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                DateTime.fromMillisecondsSinceEpoch(
                                  current.TimeSent,
                                ).formatDate(),
                              ),
                            ),
                          ),
                        );
                      return messageWidget(msg, index);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  String emojiCount(MessagesModel model) {
    Map<dynamic, int> counts = {};

    model.Reaction!.forEach(
      (e) => counts.update(e['Text'], (value) => value + 1, ifAbsent: () => 1),
    );
    String em = '';
    em = counts
        .toString()
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll(':', '')
        .replaceAll('1', '')
        .replaceAll(',', '');
    // print(em);
    return em;
  }

  bool isNewDate(MessagesModel current, MessagesModel? previous) {
    if (previous == null) return true;
    DateTime currentD = DateTime.fromMillisecondsSinceEpoch(current.TimeSent);
    DateTime d1 = DateTime(currentD.year, currentD.month, currentD.day);
    DateTime previousD = DateTime.fromMillisecondsSinceEpoch(previous.TimeSent);
    DateTime d2 = DateTime(previousD.year, previousD.month, previousD.day);

    return d1 != d2;
  }

  GestureDetector messageWidget(MessagesModel msg, int msgIndex) {
    return GestureDetector(
      onLongPress: () => messageSelect.value = msgIndex,
      onTap: () {
        final updatedList = valuecontroller.selectedMsgs;
        if (updatedList.isNotEmpty) {
          if (valuecontroller.selectedMsgs.any(
            (element) => element.messageId == msg.messageId,
          )) {
            valuecontroller.removeValue(msg);
          } else {
            valuecontroller.addValue(msg);
          }
        } else {
          messageSelect.value = null;
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (valuecontroller.selectedMsgs.isNotEmpty)
            Checkbox(
              value: valuecontroller.selectedMsgs.any(
                (element) => element.messageId == msg.messageId,
              ),
              onChanged: (value) {},
              shape: CircleBorder(),
              activeColor: Colors.green.shade400,
            ),
          Expanded(
            child: Dismissible(
              key: ValueKey(msg.messageId),
              direction: DismissDirection.horizontal, // Left to right
              background: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: EdgeInsets.all(8.0),
                  margin: EdgeInsets.only(left: 15),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                  child: Icon(Icons.reply),
                ),
              ),

              confirmDismiss: (direction) async {
                if (direction.name == 'endToStart' &&
                    msg.SenderId.isMe &&
                    !msg.ReceiverId.isMe)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MsgStatus_screen(msg: msg),
                    ),
                  );
                else if (direction.name == 'startToEnd')
                  RepliedMsg.value = msg;
                return false;
              },
              child: Align(
                alignment:
                    msg.SenderId.isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment:
                      msg.SenderId.isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment:
                          msg.SenderId.isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                      children: [
                        msg.Type == 'Record'
                            ? Record_widget(message: msg)
                            : msg.Type == 'Sticker'
                            ? StickersView_widget(message: msg)
                            // : msg.Type == 'Photo' || msg.Type == 'Video'
                            // ? Media_widget(message: msg)
                            : msg.Type == 'Media'
                            ? MultiMedia_widget(msg: msg)
                            : ChatBubble(message: msg),
                        if (msg.Reaction != null && msg.Reaction!.isNotEmpty)
                          TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: Size(85, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              alignment: Alignment.centerLeft,
                            ),
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    8.0,
                                  ),
                                ),
                                showDragHandle: true,
                                builder:
                                    (context) => Container(
                                      child: ListView.builder(
                                        itemCount: msg.Reaction!.length,
                                        itemBuilder:
                                            (context, index) => StreamBuilder(
                                              stream: FirestorController
                                                  .instance
                                                  .customProfileFieldStream(
                                                    msg.Reaction![index]['TextMakerId'],
                                                  ),
                                              builder: (context, snapshot) {
                                                if (snapshot.hasData)
                                                  return ListTile(
                                                    leading: CachedNetworkImage(
                                                      imageUrl:
                                                          snapshot.data!.photo,
                                                      imageBuilder:
                                                          (
                                                            context,
                                                            imageProvider,
                                                          ) => CircleAvatar(
                                                            backgroundImage:
                                                                imageProvider,
                                                          ),
                                                    ),
                                                    title: Text(
                                                      snapshot.data!.name,
                                                      style: TextStyle(
                                                        fontSize:
                                                            context.MiddleFont,
                                                      ),
                                                    ),
                                                    trailing: Text(
                                                      msg.Reaction![index]['Text'],
                                                      style: TextStyle(
                                                        fontSize:
                                                            context.LargeFont,
                                                      ),
                                                    ),
                                                  );
                                                return SizedBox();
                                              },
                                            ),
                                      ),
                                    ),
                              );
                            },
                            child: Text(emojiCount(msg)),
                          ),
                      ],
                    ),
                    SelectMessage_widget(
                      messageSelect: messageSelect,
                      messageIndex: msgIndex,
                      message: msg,
                      contactId: widget.contactData.id!,
                      RepliedMsg: RepliedMsg,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconButton deleteMsgIcon() {
    return IconButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          builder:
              (context) => SizedBox(
                height: context.ScreenHeight / 4,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: context.ScreenWidth / 6),
                        Text('Delete message?'),

                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close),
                        ),
                      ],
                    ),
                    Container(
                      margin: EdgeInsets.fromLTRB(
                        10,
                        context.SmallFont / 1.3,
                        10,
                        0,
                      ),
                      decoration: BoxDecoration(
                        color:
                            context.isDark
                                ? Colors.grey.shade800
                                : Colors.black12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (valuecontroller.selectedMsgs.every(
                            (msg) => msg.DeliveredId != [] && msg.SenderId.isMe,
                          ))
                            TextButton(
                              onPressed: () async {
                                final selected = valuecontroller.selectedMsgs;
                                for (var element in selected) {
                                  FirestorController.instance.deleteMessage(
                                    element,
                                    everyOne: true,
                                  );
                                }
                                valuecontroller.clearAllValue();
                                Navigator.pop(context);
                              },
                              child: Text(
                                'Delete for everyone',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          Divider(height: 0),
                          TextButton(
                            onPressed: () {
                              final selected = valuecontroller.selectedMsgs;
                              for (var element in selected) {
                                FirestorController.instance.deleteMessage(
                                  element,
                                );
                              }
                              valuecontroller.clearAllValue();

                              Navigator.pop(context);
                            },
                            child: Text(
                              'Delete for me',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        );
      },
      icon: Icon(Icons.delete_rounded),
    );
  }

  String _generateId() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure(); // يولد أرقام عشوائية آمنة
    return List.generate(20, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
