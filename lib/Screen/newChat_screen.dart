import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';

import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Screen/contact_screen.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:flutter/material.dart';

class NewChat_screen extends StatefulWidget {
  const NewChat_screen({super.key});

  @override
  State<NewChat_screen> createState() => _NewChat_screenState();
}

class _NewChat_screenState extends State<NewChat_screen> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      snap: true,
      maxChildSize: 0.95,
      initialChildSize: 0.95,
      builder:
          (context, scrollController) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: context.ScreenWidth / 7),
                    Text(
                      'New chat',
                      style: TextStyle(fontSize: context.LargeFont),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 5, 15, 5),
                child: Custom_filed(
                  fieldmodel(icon: Icon(Icons.search), hinttext: 'Search name'),
                ),
              ),
              Expanded(
                child: StreamBuilder(
                  stream: FirestorController.instance.FriendsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.data == null) return SizedBox();

                    final friendDocs = snapshot.data!.docs;
                    final friendIds = friendDocs.map((e) => e.id).toList();

                    return FutureBuilder<Map<String, List<AccountModel>>>(
                      future: getGroupedFriends(friendIds),
                      builder: (context, snapshot2) {
                        if (snapshot2.data == null) return SizedBox();

                        final grouped = snapshot2.data!;
                        final letters = grouped.keys.toList()..sort();

                        return ListView(
                          controller: scrollController,
                          children: [
                            // Static buttons
                            decorationWidget(
                              Column(
                                children: [
                                  ListTile(
                                    dense: true,
                                    leading: Icon(Icons.group_outlined),
                                    title: Text('New group'),
                                  ),
                                  Divider(height: 0),
                                  ListTile(
                                    dense: true,
                                    leading: Icon(
                                      Icons.person_add_alt_1_outlined,
                                    ),
                                    title: Text('New contact'),
                                  ),
                                  Divider(height: 0),
                                  ListTile(
                                    dense: true,
                                    leading: Icon(Icons.control_camera),
                                    title: Text('Chat with Ais'),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                'Contacts on WhatsApp',
                                style: TextStyle(
                                  fontSize: context.MiddleFont,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),
                            decorationWidget(
                              StreamBuilder(
                                stream:
                                    FirestorController.instance
                                        .ProfileFieldStream(),
                                builder: (context, snapshot3) {
                                  if (snapshot3.data == null) return SizedBox();
                                  return _friendTile(snapshot3.data!);
                                },
                              ),
                            ),

                            for (String letter in letters) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                child: Text(
                                  letter,
                                  style: TextStyle(
                                    fontSize: context.MiddleFont,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                              decorationWidget(
                                Column(
                                  children: [
                                    ...grouped[letter]!.asMap().entries.map((
                                      entry,
                                    ) {
                                      final index = entry.key;
                                      final user = entry.value;
                                      final isLast =
                                          index == grouped[letter]!.length - 1;

                                      return _friendTile(user, isLast: isLast);
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }

  Container decorationWidget(Widget child) {
    return Container(
      padding: EdgeInsets.only(top: 8.0, bottom: 8.0),
      margin: EdgeInsets.fromLTRB(10, 5, 10, 5),
      decoration: BoxDecoration(color: Color(0xffc1c7c3).withAlpha(25)),
      child: child,
    );
  }

  Future<Map<String, List<AccountModel>>> getGroupedFriends(
    List<String> friendIds,
  ) async {
    List<AccountModel> allFriends = [];

    for (String id in friendIds) {
      var doc =
          await FirestorController.instance.customProfileFieldStream(id).first;
      allFriends.add(doc);
    }

    // ترتيب الأسماء
    allFriends.sort((a, b) => a.name[0].compareTo(b.name[0]));

    // تجميعهم حسب أول حرف
    Map<String, List<AccountModel>> grouped = {};

    for (var user in allFriends) {
      String letter = user.name[0].toUpperCase();
      grouped.putIfAbsent(letter, () => []).add(user);
    }

    return grouped;
  }

  Column _friendTile(AccountModel user, {bool isLast = true}) {
    return Column(
      children: [
        ListTile(
          dense: true,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Contact_screen(contactData: user),
                ),
              ),
          leading: CachedNetworkImage(
            imageUrl: user.photo,
            imageBuilder:
                (context, imageProvider) =>
                    CircleAvatar(backgroundImage: imageProvider),
          ),
          title: Text(user.name + (user.id!.isMe ? ' (You)' : '')),
          subtitle: Text(user.about),
        ),
        if (!isLast) Divider(height: 0),
      ],
    );
  }
}
