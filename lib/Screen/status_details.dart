import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/status_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/sendMsgBar_widget.dart';
import 'package:flutter/material.dart';

class Status_detail extends StatefulWidget {
  final AccountModel owner;
  final List<StatusModel> status;
  const Status_detail({super.key, required this.status, required this.owner});

  @override
  State<Status_detail> createState() => _Status_detailState();
}

class _Status_detailState extends State<Status_detail> {
  int _currentIndex = 0;
  Timer? _timer;
  double _progress = 0;
  bool isPaused = false;
  TextEditingController chatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    startStoryTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.status[_currentIndex];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(context.ScreenWidth, context.ScreenHeight / 25),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: List.generate(widget.status.length, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: LinearProgressIndicator(
                        value:
                            index == _currentIndex
                                ? _progress
                                : index < _currentIndex
                                ? 1
                                : 0,
                        minHeight: 4,
                      ),
                    ),
                  );
                }),
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back),
                ),
                CircleAvatar(backgroundImage: NetworkImage(widget.owner.photo)),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '  ${widget.owner.name}',
                      style: TextStyle(fontSize: context.MiddleFont),
                    ),
                    Text('  ' + story.TimeStamp.formatHour.split('ago')[0]),
                  ],
                ),
                Spacer(),
                PopupMenuButton(
                  icon: Icon(Icons.more_horiz),
                  position: PopupMenuPosition.under,
                  itemBuilder: (context) => [],
                ),
              ],
            ),
          ],
        ),
      ),
      bottomSheet: SendMsgBar_widget(
        contactData: widget.owner,
        RepliedText: {'Value': story.Value},
      ),
      body: GestureDetector(
        onTapUp: (details) {
          if (details.localPosition.dx > context.ScreenWidth / 2) {
            goToNextStory();
          } else {
            goToPreviousStory();
          }
        },
        onLongPress: () {
          isPaused = true;
          setState(() {});
        },
        onLongPressUp: () {
          isPaused = false;
          setState(() {});
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CachedNetworkImage(imageUrl: story.Value),
            Text(story.Caption, style: TextStyle(fontSize: context.LargeFont)),
          ],
        ),
      ),
    );
  }

  void startStoryTimer() {
    _timer?.cancel();
    _progress = 0;

    final duration = Duration(seconds: 5);
    final tick = duration.inMilliseconds ~/ 100;

    _timer = Timer.periodic(Duration(milliseconds: tick), (timer) {
      if (!isPaused) {
        setState(() => _progress += 0.01);

        if (_progress >= 1.0) {
          timer.cancel();
          goToNextStory();
        }
      }
    });
  }

  void goToNextStory() {
    if (_currentIndex < widget.status.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      Navigator.pop(context); // End of stories
    }
    startStoryTimer();
  }

  void goToPreviousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
    startStoryTimer();
  }
}
