import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/urlFatch_widget.dart';
import 'package:chat_app/Widgets/video_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatFiles_screen extends StatefulWidget {
  final AccountModel contactData;
  const ChatFiles_screen({super.key, required this.contactData});

  @override
  State<ChatFiles_screen> createState() => _ChatFiles_screenState();
}

class _ChatFiles_screenState extends State<ChatFiles_screen> {
  Map<String, List<String>> media = {};
  Map<String, List<MessagesModel>> links = {};
  Map<String, List<MessagesModel>> docs = {};
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: TabBar(
            indicatorWeight: 3,
            isScrollable: false,
            dividerColor: Colors.transparent,
            labelColor: context.defaultColor,
            unselectedLabelColor: Colors.grey,
            tabs: [Tab(text: "Media"), Tab(text: "Links"), Tab(text: "Docs")],
          ),

          actions: [TextButton(onPressed: () {}, child: Text('Select'))],
        ),
        body: StreamBuilder(
          stream: FirestorController.instance.chatMessagesStream(
            widget.contactData.id!,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasData) groupMessages(snapshot.data!);
            return TabBarView(
              children: [
                ListView.separated(
                  itemCount: media.keys.toList().length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    String month = media.keys.toList()[index];
                    List<String> items = media[month]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Text(
                            month,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 2,
                                mainAxisSpacing: 2,
                              ),
                          itemBuilder: (context, i) {
                            if (items[i].contains('mp4'))
                              return FittedBox(
                                child: SizedBox(
                                  width: MediaQuery.of(context).size.height / 4,
                                  child: Video_widget(
                                    videoUrl: items[i],
                                    isMedia: true,
                                  ),
                                ),
                              );
                            else
                              return CachedNetworkImage(
                                imageUrl: items[i],
                                fit: BoxFit.cover,
                              );
                          },
                        ),
                      ],
                    );
                  },
                ),
                ListView.separated(
                  itemCount: links.keys.toList().length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    String month = links.keys.toList()[index];
                    List<MessagesModel> items = links[month]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Text(
                            month,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          itemBuilder: (context, i) {
                            return UrlFetch_widget(url: items[i].Text);
                          },
                        ),
                      ],
                    );
                  },
                ),
                Text('data'),
              ],
            );
          },
        ),
      ),
    );
  }

  void groupMessages(List<MessagesModel> messages) {
    links.clear();
    media.clear();
    docs.clear();
    for (var msg in messages) {
      String key = DateFormat('MMMM yyyy').format(
        DateTime.fromMillisecondsSinceEpoch(msg.TimeSent),
      ); // ex: "January 2023"
      if (msg.Type == 'Media') {
        if (!media.containsKey(key)) {
          media[key] = [];
        }
        msg.Media!.forEach((element) {
          media[key]!.add(element);
        });
      } else if (msg.Type == 'Text' && msg.Text.contains('http')) {
        if (!links.containsKey(key)) {
          links[key] = [];
        }
        links[key]!.add(msg);
      } else if (msg.Type == 'Docs') {
        if (!docs.containsKey(key)) {
          docs[key] = [];
        }
        docs[key]!.add(msg);
      }
    }
  }
}
