import 'dart:convert';

import 'package:chat_app/Controoler/values_controller.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/States/values_states.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectMessage_widget extends StatefulWidget {
  final MessagesModel message;
  final ValueNotifier<int?> messageSelect;
  final int messageIndex;
  final String contactId;
  final ValueNotifier<MessagesModel?> RepliedMsg;
  const SelectMessage_widget({
    super.key,
    required this.messageSelect,
    required this.messageIndex,
    required this.message,
    required this.contactId,
    required this.RepliedMsg,
  });

  @override
  State<SelectMessage_widget> createState() => _SelectMessage_widgetState();
}

class _SelectMessage_widgetState extends State<SelectMessage_widget> {
  final reactions = ['👍', '❤️', '😂', '😮', '😢', '😡', '👏', '🙏'];
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ValuesController, ValuesStates>(
      builder:
          (context, state) => ValueListenableBuilder(
            valueListenable: widget.messageSelect,
            builder: (context, value, child) {
              if (value == widget.messageIndex)
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PopupMenuButton(
                      position: PopupMenuPosition.under,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10),
                      ),
                      onSelected: (value) {
                        if (value == 'Delete') {
                          BlocProvider.of<ValuesController>(
                            context,
                          ).addValue(widget.message);
                        } else if (value == 'Copy') {
                          Clipboard.setData(
                            ClipboardData(text: widget.message.Text),
                          );
                        } else if (value == 'Replay') {
                          widget.RepliedMsg.value = widget.message;
                        }
                        widget.messageSelect.value = null;
                      },
                      itemBuilder:
                          (context) => [
                            PopupMenuItem(
                              value: 'Replay',
                              child: Text('Replay'),
                            ),
                            PopupMenuItem(
                              value: 'Forward',
                              child: Text('Forward'),
                            ),
                            PopupMenuItem(value: 'Copy', child: Text('Copy')),
                            PopupMenuItem(
                              value: 'Delete',
                              child: Text('Delete'),
                            ),
                          ],
                    ),
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        Container(
                          height: 50,
                          width: context.ScreenWidth / 1.5,
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: ListView.builder(
                            itemCount: reactions.length,
                            padding: EdgeInsets.only(right: 30),
                            scrollDirection: Axis.horizontal,
                            itemBuilder:
                                (context, index) => IconButton(
                                  style: IconButton.styleFrom(
                                    padding: EdgeInsets.only(
                                      left: 15,
                                      right: 15,
                                    ),
                                    backgroundColor:
                                        jsonEncode(
                                              widget.message.Reaction,
                                            ).contains(
                                              '{"Text":"${reactions[index]}","TextMakerId":"${FirebaseAuth.instance.currentUser!.uid}"}',
                                            )
                                            ? Colors.grey.shade200
                                            : Colors.transparent,
                                  ),
                                  onPressed: () => sendEmoji(index),
                                  icon: Text(
                                    reactions[index],
                                    style: TextStyle(
                                      fontSize: context.LargeFont * 1.1,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.grey.shade300,
                          ),
                          onPressed: () {},
                          icon: Icon(Icons.add, size: context.IconSize),
                        ),
                      ],
                    ),
                  ],
                );
              else
                return SizedBox();
            },
          ),
    );
  }

  void sendEmoji(int index) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final messageRef = FirebaseFirestore.instance
        .collection('User')
        .doc(uid)
        .collection('Chats')
        .doc(widget.contactId)
        .collection('Messages')
        .doc(widget.message.messageId);

    // 🔄 Fetch message document
    final snap = await messageRef.get();
    final reactionsArr = List<Map<String, dynamic>>.from(
      snap.data()?['Reaction'] ?? [],
    );

    // 🔍 Check if user has already reacted
    final existingIndex = reactionsArr.indexWhere(
      (reaction) => reaction['TextMakerId'] == uid,
    );

    if (existingIndex != -1) {
      final existingReaction = reactionsArr[existingIndex]['Text'];
      if (existingReaction == reactions[index]) {
        // 👉 Same reaction tapped again — remove
        reactionsArr.removeAt(existingIndex);
      } else {
        // 👉 Different reaction — update
        reactionsArr[existingIndex]['Text'] = reactions[index];
      }
    } else {
      // ➕ No previous reaction — add new
      reactionsArr.add({"Text": reactions[index], "TextMakerId": uid});
    }

    // 💾 Save updated reactions to Firestore
    await messageRef.update({"Reaction": reactionsArr});
    widget.messageSelect.value = null;
  }
}
