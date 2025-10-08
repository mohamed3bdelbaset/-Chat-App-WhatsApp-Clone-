import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Controoler/storage_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/camara_widget.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:chat_app/Widgets/more_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// ignore: must_be_immutable
class SendMsgBar_widget extends StatefulWidget {
  final AccountModel contactData;
  ScrollController? scrollController;
  final Map? RepliedText;
  ValueNotifier<MessagesModel?>? RepliedMsg;
  ValueNotifier<bool>? isScroling;
  SendMsgBar_widget({
    super.key,
    required this.contactData,
    this.RepliedMsg,
    this.scrollController,
    this.RepliedText,
    this.isScroling,
  });

  @override
  State<SendMsgBar_widget> createState() => _SendMsgBar_widgetState();
}

class _SendMsgBar_widgetState extends State<SendMsgBar_widget> {
  bool recordAudio = false;
  bool isHold = false;
  Offset? _startPosition;
  List<File> imagePickerResult = [];
  final RecorderController recorderController = RecorderController();
  TextEditingController chatController = TextEditingController();
  bool stikerButtom = false;
  bool moreButtomEnable = false;

  @override
  void initState() {
    super.initState();
    recorderController.checkPermission();
  }

  @override
  void dispose() {
    super.dispose();
    recorderController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ValueListenableBuilder(
          valueListenable: widget.isScroling ?? ValueNotifier(false),
          builder: (context, value, child) {
            if (value)
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: IconButton(
                  onPressed: () {
                    widget.scrollController!.animateTo(
                      widget.scrollController!.position.maxScrollExtent * 200,
                      curve: Curves.bounceInOut,
                      duration: Duration(milliseconds: 200),
                    );
                  },
                  padding: EdgeInsets.all(10),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        context.isDark ? Color(0xff181816) : Color(0xffeeede9),
                  ),
                  icon: Icon(Icons.keyboard_arrow_down, size: context.IconSize),
                ),
              );
            else
              return SizedBox();
          },
        ),
        // ignore: deprecated_member_use
        WillPopScope(
          onWillPop: () async {
            if (moreButtomEnable || stikerButtom) {
              moreButtomEnable = false;
              stikerButtom = false;
              setState(() {});
              return false;
            } else {
              return true;
            }
          },
          child: Container(
            padding: EdgeInsets.all(8.0),
            color: context.isDark ? Color(0xff181816) : Color(0xffeeede9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder(
                  valueListenable: widget.RepliedMsg ?? ValueNotifier(null),
                  builder: (context, value, child) {
                    if (value != null)
                      return IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              VerticalDivider(
                                color:
                                    value.SenderId.isMe
                                        ? Colors.green
                                        : Colors.red,
                                thickness: 3,
                                width: 0,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  StreamBuilder(
                                    stream: FirestorController.instance
                                        .customProfileFieldStream(
                                          value.SenderId,
                                        ),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData)
                                        return SizedBox();
                                      else
                                        return Text(
                                          value.SenderId.isMe
                                              ? '  You'
                                              : '  ${snapshot.data!.name}',
                                        );
                                    },
                                  ),
                                  Text('  ${value.formatMsgType}'),
                                ],
                              ),
                              Spacer(),
                              if (value.Type == 'Media' &&
                                  value.Media!.length == 1)
                                CachedNetworkImage(
                                  imageUrl: value.Media!.first,
                                  height: context.IconSize * 2,
                                  width: context.IconSize * 2,
                                ),
                              IconButton(
                                onPressed: () {
                                  widget.RepliedMsg!.value = null;
                                },
                                icon: Icon(Icons.close),
                              ),
                            ],
                          ),
                        ),
                      );
                    else
                      return SizedBox();
                  },
                ),
                Row(
                  children: [
                    if (!recordAudio)
                      IconButton(
                        onPressed: () {
                          stikerButtom = false;
                          moreButtomEnable = !moreButtomEnable;
                          setState(() {});
                        },
                        icon: Icon(Icons.add),
                      ),
                    if (recordAudio)
                      StreamBuilder(
                        stream: recorderController.onCurrentDuration,
                        builder:
                            (context, snapshot) => Text(
                              '  ${(snapshot.data ?? Duration.zero).format}   ',
                            ),
                      ),
                    Expanded(
                      child:
                          recordAudio
                              ? Stack(
                                alignment: Alignment.center,
                                children: [
                                  AudioWaveforms(
                                    recorderController: recorderController,
                                    waveStyle: WaveStyle(
                                      waveColor: Colors.grey,
                                      extendWaveform: true,
                                      showMiddleLine: false,
                                    ),
                                    size: Size(context.ScreenWidth, 50),
                                  ),
                                  if (!isHold)
                                    Container(
                                      padding: EdgeInsets.only(
                                        left: 5,
                                        right: 5,
                                      ),
                                      color:
                                          context.isDark
                                              ? Color(0xff181816)
                                              : Color(0xffeeede9),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.arrow_back_ios),
                                          Text('Slide To Cancel'),
                                        ],
                                      ),
                                    ),
                                ],
                              )
                              : chatBar(),
                    ),
                    if (chatController.text.isEmpty) ...{
                      if (!recordAudio)
                        IconButton(
                          onPressed: () => pickImage(),
                          icon: Icon(Icons.camera_alt_outlined),
                        ),
                      if (!isHold)
                        GestureDetector(
                          onLongPressStart: (details) {
                            if (recorderController.hasPermission) {
                              recorderController
                                  .record(); // By default saves file with datetime as name.
                              recordAudio = true;
                              _startPosition = details.globalPosition;

                              setState(() {});
                            }
                          },
                          onLongPressEnd: (details) => sendRecord(),
                          onLongPressMoveUpdate: (details) {
                            print(details.globalPosition);
                            final currentPosition = details.globalPosition;
                            final dx = currentPosition.dx - _startPosition!.dx;
                            final dy = currentPosition.dy - _startPosition!.dy;

                            if (dx < -80) {
                              recorderController.stop();
                              recordAudio = false;
                              // 👈 Swipe left to cancel
                              setState(() {});
                              print('❌ Swipe left to cancel');
                            } else if (dy < -80) {
                              isHold = true;
                              // 👆 Swipe up to lock
                              setState(() {});
                              print('🔒 Swipe up to lock');
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Icon(
                              Icons.mic_none_sharp,
                              size: context.IconSize,
                            ),
                          ),
                        ),
                    } else ...{
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: IconButton(
                          onPressed:
                              () => sendMessage(chatController.text, 'Text'),
                          style: IconButton.styleFrom(
                            backgroundColor: Color(0xff25be61),
                          ),
                          icon: Icon(
                            Icons.send,
                            color: Colors.grey.shade700,
                            size: context.IconSize,
                          ),
                        ),
                      ),
                    },
                  ],
                ),
                if (recordAudio && isHold)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () async {
                          recorderController.stop();
                          recordAudio = false;
                          isHold = false;
                          setState(() {});
                        },
                        icon: Icon(Icons.delete, size: context.IconSize),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          if (recorderController.isRecording) {
                            recorderController.pause();
                          } else {
                            recorderController.record();
                          }
                          setState(() {});
                        },
                        style: OutlinedButton.styleFrom(
                          shape: CircleBorder(),
                          side: BorderSide(
                            color:
                                recorderController.isRecording
                                    ? Colors.red
                                    : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          recorderController.isRecording
                              ? Icons.pause
                              : Icons.mic,
                          color: Colors.red,
                          size: context.IconSize,
                        ),
                      ),
                      IconButton(
                        onPressed: () => sendRecord(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.greenAccent.shade700,
                        ),
                        icon: Icon(
                          Icons.send,
                          color: Colors.grey.shade700,
                          size: context.IconSize,
                        ),
                      ),
                    ],
                  ),
                if (stikerButtom) stickerWidget(),
                More_widget(
                  contact: widget.contactData,
                  moreButtomEnable: moreButtomEnable,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Custom_filed chatBar() {
    return Custom_filed(
      fieldmodel(
        controller: chatController,
        onSubmit: (X) => sendMessage(chatController.text, 'Text'),
        onChange: (X) => setState(() {}),
        onTap: () {
          stikerButtom = false;
          moreButtomEnable = false;
          setState(() {});
        },
        borderRadius: 8.0,
        actiontype: TextInputAction.done,
        suffixIcon: IconButton(
          onPressed: () {
            stikerButtom = !stikerButtom;
            moreButtomEnable = false;
            setState(() {});
          },
          icon: Icon(Icons.note_outlined),
        ),
      ),
    );
  }

  void pickImage() async {
    XFile? pickedImage = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );

    if (pickedImage != null) {
      File file = File(pickedImage.path);
      imagePickerResult.add(file);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => Camara_widget(
                images: imagePickerResult,
                contactData: widget.contactData,
              ),
        ),
      );
      setState(() {});
    }
  }

  void sendMessage(String message, String type, {String? recordDuration}) {
    FirestorController.instance.sendMessage(
      msg: MessagesModel(
        SenderId: FirebaseAuth.instance.currentUser!.uid,
        ReceiverId: widget.contactData.id!,
        Text: message,
        RepliedText: widget.RepliedText,
        TimeSent: DateTime.now().millisecondsSinceEpoch,
        Type: type,
        SeenId: [],
        DeliveredId: [],
        Listen: recordDuration != null ? [] : null,
        RecordDuration: recordDuration,
      ),
      reciver: widget.contactData,
    );
    if (widget.scrollController != null)
      widget.scrollController!.animateTo(
        widget.scrollController!.position.maxScrollExtent + 350,
        curve: Curves.bounceInOut,
        duration: Duration(milliseconds: 100),
      );
    chatController.clear();
  }

  void sendRecord() async {
    String path = await recorderController.stop() ?? '';
    StorageController.upload(File(path), fileType: 'record').then(
      (value) => sendMessage(
        value,
        'Record',
        recordDuration: '${recorderController.recordedDuration.format}',
      ),
    );
    print(path);
    recordAudio = false;
    isHold = false;

    setState(() {});
  }

  Container stickerWidget() {
    return Container(
      height: context.ScreenHeight / 3.8,
      color: context.isDark ? Color(0xff181816) : Color(0xffeeede9),
      child: StreamBuilder(
        stream: FirestorController.instance.stickerStream(),
        builder:
            (context, snapshot) => GridView.builder(
              itemCount: snapshot.data != null ? snapshot.data!.length : 0,
              padding: EdgeInsets.all(8.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
              ),
              itemBuilder:
                  (context, index) => GestureDetector(
                    onTap: () {
                      sendMessage(snapshot.data![index].imageUrl, 'Sticker');
                    },
                    child: Image.network(snapshot.data![index].imageUrl),
                  ),
            ),
      ),
    );
  }
}
