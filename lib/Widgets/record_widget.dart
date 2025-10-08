import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/msgDecoration_widget.dart';
import 'package:chat_app/Widgets/msgStatus_widget.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class Record_widget extends StatefulWidget {
  final MessagesModel message;

  const Record_widget({super.key, required this.message});

  @override
  State<Record_widget> createState() => _Record_widgetState();
}

class _Record_widgetState extends State<Record_widget> {
  final AudioPlayer playerController = AudioPlayer();
  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MessageDecoration(
      message: widget.message,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              senderImage(),
              StreamBuilder(
                stream: playerController.playerStateStream,
                builder: (context, snapshot) {
                  return IconButton(
                    onPressed: () async {
                      await playerController.setAudioSource(
                        AudioSource.uri(Uri.parse(widget.message.Text)),
                      );
                      if (isPlaying(snapshot)) {
                        playerController.pause();
                      } else {
                        playerController.play();
                        if (!widget.message.Listen!.usersIsDo(
                          widget.message.ReceiverId,
                        ))
                          FirestorController.instance.recordPlay(
                            widget.message,
                          );
                      }
                    },
                    icon: Icon(
                      isPlaying(snapshot) ? Icons.pause : Icons.play_arrow,
                    ),
                  );
                },
              ),
              Icon(
                Icons.circle,
                color:
                    widget.message.Listen!.usersIsDo(widget.message.ReceiverId)
                        ? Colors.blue
                        : Colors.grey,
                size: context.MiddleFont,
              ),
              Expanded(
                child: Image.asset(
                  'assets/wave.png',
                  height: context.IconSize * 1.5,
                  color: Colors.grey.shade900,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '  ${widget.message.RecordDuration}',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: context.SmallFont,
                ),
              ),

              Spacer(),
              Text(
                '${widget.message.TimeSent.formatDateTime}  ',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: context.SmallFont,
                ),
              ),
              MsgStatus_widget(msg: widget.message),
            ],
          ),
        ],
      ),
    );
  }

  // void loadRecord() async {
  // // Step 2: Get local directory
  // final directory =
  //     await getTemporaryDirectory(); // or getApplicationDocumentsDirectory()
  // final filePath = '${directory.path}/Clone';
  // // Download the audio file
  // final response = await http.get(Uri.parse(widget.message.Text));
  // final file = File(filePath);
  // File la = await file.writeAsBytes(response.bodyBytes);
  // playerController
  //     .preparePlayer(path: la.path)
  //     .whenComplete(() => setState(() {}));
  // await playerController.setFinishMode(finishMode: FinishMode.pause);
  // setState(() {});
  // }

  bool isPlaying(AsyncSnapshot<PlayerState> snapshot) =>
      snapshot.data != null &&
      snapshot.data!.playing &&
      snapshot.data!.processingState != ProcessingState.completed;

  StreamBuilder senderImage() {
    return StreamBuilder(
      stream: FirestorController.instance.customProfileFieldStream(
        widget.message.SenderId,
      ),
      builder:
          (context, snapshot) => Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: EdgeInsets.all(5),
                child: CircleAvatar(
                  backgroundImage:
                      snapshot.data != null
                          ? NetworkImage(snapshot.data!.photo)
                          : null,
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Icon(
                  Icons.mic,
                  color:
                      widget.message.Listen!.usersIsDo(
                            widget.message.ReceiverId,
                          )
                          ? Colors.blue
                          : Colors.grey,
                ),
              ),
            ],
          ),
    );
  }
}
