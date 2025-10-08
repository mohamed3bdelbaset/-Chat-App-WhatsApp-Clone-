import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Screen/status_details.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/appbar_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Status_scrren extends StatefulWidget {
  const Status_scrren({super.key});

  @override
  State<Status_scrren> createState() => _Status_scrrenState();
}

class _Status_scrrenState extends State<Status_scrren> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: PopupMenuButton(itemBuilder: (context) => [])),
      body: CustomScrollView(
        slivers: [
          Appbar_widget(title: 'Status', hintText: 'Search', onSubmit: (x) {}),

          SliverPadding(
            padding: EdgeInsets.only(top: 8),
            sliver: SliverToBoxAdapter(
              child: StreamBuilder(
                stream: FirestorController.instance.ProfileFieldStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return SizedBox();
                  return StreamBuilder(
                    stream: FirestorController.instance.statusDataStream(
                      snapshot.data!.id!,
                    ),
                    builder: (context, snapshot2) {
                      bool haveSatus =
                          snapshot2.data != null && snapshot2.data!.isNotEmpty;
                      return ListTile(
                        leading: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () {},
                              child: CachedNetworkImage(
                                height: context.IconSize * 2.8,
                                width: context.IconSize * 2.8,
                                imageUrl:
                                    haveSatus
                                        ? snapshot2.data!.last.Value
                                        : snapshot.data!.photo,
                                imageBuilder:
                                    (context, imageProvider) => Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.grey.shade700,
                                          width: 2,
                                        ),
                                        image: DecorationImage(
                                          image: imageProvider,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                            Container(
                              width: context.IconSize,
                              height: context.IconSize,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: Colors.black,
                                size: context.SmallFont,
                              ),
                            ),
                          ],
                        ),
                        title: Text(
                          haveSatus ? 'My status' : 'Add status',
                          style: TextStyle(fontSize: context.MiddleFont),
                        ),
                        subtitle: Text(
                          haveSatus
                              ? '${formatDate(snapshot2.data!.last.TimeStamp)}'
                              : 'Disappears after 24 hours',
                          style: TextStyle(fontSize: context.SmallFont),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {},
                              icon: Icon(
                                Icons.add_a_photo_rounded,
                                size: context.IconSize,
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: Icon(Icons.edit, size: context.IconSize),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          StreamBuilder(
            stream: FirestorController.instance.FriendsStream(),
            builder: (context, snapshot2) {
              if (!snapshot2.hasData) return SliverToBoxAdapter();

              final docs = snapshot2.data!.docs;

              return SliverList(
                delegate: SliverChildListDelegate([
                  ...docs.map((doc) {
                    return buildStatusTile(doc, docs, "Recent Status");
                  }),
                  ...docs.map((doc) {
                    return buildStatusTile(
                      doc,
                      docs,
                      "Viewed Status",
                      viewd: true,
                    );
                  }),
                ]),
              );
            },
          ),
        ],
      ),
    );
  }

  StreamBuilder buildStatusTile(
    QueryDocumentSnapshot<Object?> doc,
    List<QueryDocumentSnapshot<Object?>> docs,
    String title, {
    bool viewd = false,
  }) {
    return StreamBuilder(
      stream: FirestorController.instance.customProfileFieldStream(doc.id),
      builder: (context, snapshot3) {
        if (!snapshot3.hasData) return SizedBox();
        AccountModel friend = snapshot3.data!;
        return StreamBuilder(
          stream: FirestorController.instance.statusDataStream(doc.id),
          builder: (context, snapshot4) {
            if (!snapshot4.hasData || snapshot4.data!.isEmpty)
              return SizedBox();

            final lastStatus = snapshot4.data!.last;
            final views = List<String>.from(lastStatus.Views);
            final currentUid = FirebaseAuth.instance.currentUser!.uid;
            final isUnseen = !views.contains(currentUid);
            DateTime date = DateTime.fromMillisecondsSinceEpoch(
              lastStatus.TimeStamp,
            );
            Duration difference = DateTime.now().difference(date);
            bool expired = difference.inDays >= 1;

            if (viewd && isUnseen) return SizedBox();
            if (!viewd && !isUnseen) return SizedBox();
            if (expired) return SizedBox();
            return Column(
              children: [
                if (docs.first.id == doc.id)
                  ListTile(
                    dense: true,
                    title: Text(
                      title,
                      style: TextStyle(
                        fontSize: context.MiddleFont,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ListTile(
                  leading: CachedNetworkImage(
                    imageUrl: lastStatus.Value,
                    height: context.IconSize * 2.8,
                    width: context.IconSize * 2.8,
                    imageBuilder:
                        (context, imageProvider) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isUnseen ? Colors.green : Colors.grey,
                              width: 2,
                            ),
                            image: DecorationImage(image: imageProvider),
                          ),
                        ),
                  ),
                  title: Text(friend.name),
                  subtitle: Text(formatDate(lastStatus.TimeStamp)),
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => Status_detail(
                                owner: friend,
                                status: snapshot4.data!,
                              ),
                        ),
                      ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String formatDate(int statusDate) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(statusDate);
    Duration difference = DateTime.now().difference(date);
    if (difference.inSeconds < 60) {
      return 'Now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${difference.inHours}h ago';
    }
  }
}
