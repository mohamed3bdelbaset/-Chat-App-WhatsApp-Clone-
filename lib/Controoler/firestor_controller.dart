import 'dart:convert';
import 'dart:math';

import 'package:chat_app/Controoler/notification_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/chat_model.dart';
// import 'package:chat_app/Model/groupe_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Model/status_model.dart';
import 'package:chat_app/Model/stickers_model.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestorController {
  static final FirestorController instance = FirestorController._internal();

  FirestorController._internal();

  Stream<AccountModel> ProfileFieldStream() {
    User user = FirebaseAuth.instance.currentUser!;
    AccountModel data = AccountModel(
      id: '',
      name: user.displayName ?? '',
      photo: user.photoURL ?? '',
      phone: user.phoneNumber ?? '',
      about: '',
      email: user.email ?? '',
      token: [],
    );

    FirebaseFirestore.instance.collection('User').doc(user.uid).get().then((
      value,
    ) {
      // if First login set dafault data
      if (!value.exists)
        FirebaseFirestore.instance
            .collection('User')
            .doc(user.uid)
            .set(AccountModel.toJson(data));
    });
    return FirebaseFirestore.instance
        .collection('User')
        .doc(user.uid)
        .snapshots()
        .map((event) {
          return AccountModel.fromJson(event.data()!, id: event.id);
        });
  }

  Stream<List<ChatModel>> ChatDocStream() {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    CollectionReference userCol = FirebaseFirestore.instance.collection('User');
    return userCol.doc(uid).collection('Chats').snapshots().map((event) {
      List<QueryDocumentSnapshot<Map>> chats = event.docs;
      List<ChatModel> chatData = [];
      chats.forEach((element) {
        ChatModel chatModel = ChatModel.fromJson(
          element.data(),
          chatId: element.id,
        );
        chatData.add(chatModel);
      });
      chatData.sort(
        (a, b) => DateTime.fromMillisecondsSinceEpoch(
          b.TimeSent,
        ).compareTo(DateTime.fromMillisecondsSinceEpoch(a.TimeSent)),
      );
      return chatData;
    });
  }

  //  Stream<List<GroupsModel>> GroupsDocStream() {
  //   String uid = FirebaseAuth.instance.currentUser!.uid;
  //   CollectionReference userCol = FirebaseFirestore.instance.collection('User');
  //   return userCol.doc(uid).collection('Groups').snapshots().map((event) {
  //     List<QueryDocumentSnapshot<Map>> Groups = event.docs;
  //     List<GroupsModel> GroupsData = [];
  //     Groups.forEach((element) {
  //       GroupsModel groupsModel = GroupsModel.fromJson(
  //         element.data(),
  //         chatId: element.id,
  //       );
  //       GroupsData.add(groupsModel);
  //     });
  //     GroupsData.sort(
  //       (a, b) => DateTime.fromMillisecondsSinceEpoch(
  //         b.TimeSent,
  //       ).compareTo(DateTime.fromMillisecondsSinceEpoch(a.TimeSent)),
  //     );
  //     return GroupsData;
  //   });
  // }

  void updateAccountInfo(Map<String, dynamic> data) {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      FirebaseFirestore.instance.collection('User').doc(uid).update(data);
    } catch (e) {}
  }

  Stream<List<MessagesModel>> chatMessagesStream(
    String contactId, {
    bool inChat = false,
  }) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    FirebaseFirestore instance = FirebaseFirestore.instance;
    CollectionReference userCol = instance.collection('User');
    CollectionReference chatCol = userCol.doc(uid).collection('Chats');
    CollectionReference msgCol = chatCol.doc(contactId).collection('Messages');
    return msgCol.snapshots().map((event) {
      List<QueryDocumentSnapshot<Object?>> chatData = event.docs;
      List<MessagesModel> messages = [];
      chatData.forEach((element) {
        MessagesModel message = MessagesModel.fromJson(
          json.decode(json.encode(element.data())),
          id: element.id,
        );
        _checkIsSeen(message, contactId, inChat);
        _checkIsDelivered(message, contactId);
        messages.add(message);
      });
      messages.sort(
        (a, b) => DateTime.fromMillisecondsSinceEpoch(
          a.TimeSent,
        ).compareTo(DateTime.fromMillisecondsSinceEpoch(b.TimeSent)),
      );
      return messages;
    });
  }

  void sendMessage({MessagesModel? msg, AccountModel? reciver}) async {
    String contactId = msg!.ReceiverId;
    try {
      String userUid = FirebaseAuth.instance.currentUser!.uid;
      FirebaseFirestore instance = FirebaseFirestore.instance;
      CollectionReference userCol = instance.collection('User');

      final userData = await userCol.doc(userUid).get();

      AccountModel senderData = AccountModel.fromJson(
        json.decode(json.encode(userData.data())),
        id: userData.id,
      );

      CollectionReference senderCol = userCol.doc(userUid).collection('Chats');
      final receiverCol = userCol.doc(contactId).collection('Chats');
      final senderMsgCol = senderCol.doc(contactId).collection('Messages');
      final receiverMsgCol = receiverCol.doc(userUid).collection('Messages');
      Map<String, dynamic> data = MessagesModel.toJson(msg);
      data.removeWhere((key, value) => value == null);
      Map<Object, Object?> lastMsg = {
        "LastMessage": msg.formatMsgType,
        "TimeSent": msg.TimeSent,
      };
      await senderCol.doc(contactId).update(lastMsg);

      String messageKey = _generateId();
      senderMsgCol.doc(messageKey).set(data);
      if (!msg.ReceiverId.isMe) {
        await receiverCol.doc(userUid).update(lastMsg);
        receiverMsgCol.doc(messageKey).set(data);
      }
      NotificationController.instance.sendNotifications(
        msg,
        senderData,
        reciver!.token,
      );
    } catch (e) {
      print(e);
    }
  }

  void deleteMessage(MessagesModel msg, {bool everyOne = false}) async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      FirebaseFirestore instance = FirebaseFirestore.instance;
      CollectionReference userCol = instance.collection('User');
      CollectionReference senderChatCol = userCol.doc(uid).collection('Chats');
      final reciverChatCol = userCol.doc(msg.ReceiverId).collection('Chats');
      final senderMsgCol = senderChatCol
          .doc(msg.ReceiverId)
          .collection('Messages');
      final reciverMsgCol = reciverChatCol.doc(uid).collection('Messages');
      await senderMsgCol.doc(msg.messageId).delete();
      if (everyOne) await reciverMsgCol.doc(msg.messageId).delete();

      final getData = await senderMsgCol.get();
      final data = getData.docs;
      data.sort(
        (a, b) => DateTime.fromMillisecondsSinceEpoch(
          a['TimeSent'],
        ).compareTo(DateTime.fromMillisecondsSinceEpoch(b['TimeSent'])),
      );
      Map<Object, Object?> lastMsg = {
        "LastMessage": MessagesModel.fromJson(data.last.data()).formatMsgType,
        "TimeSent": data.last['TimeSent'],
      };
      senderChatCol.doc(msg.ReceiverId).update(lastMsg);
      if (!msg.SenderId.isMe && everyOne)
        reciverChatCol.doc(uid).update(lastMsg);
    } catch (e) {
      print(e);
    }
  }

  Stream<AccountModel> customProfileFieldStream(String uid) {
    return FirebaseFirestore.instance
        .collection('User')
        .doc(uid)
        .snapshots()
        .map((event) {
          AccountModel accountModel = AccountModel.fromJson(
            event.data()!,
            id: event.id,
          );
          return accountModel;
        });
  }

  Stream<AccountModel> contactDataStream(String id) {
    String userUid = FirebaseAuth.instance.currentUser!.uid;
    CollectionReference usersCol = FirebaseFirestore.instance.collection(
      'User',
    );
    DocumentReference userDoc = usersCol.doc(userUid);
    String ContactId = userDoc.collection('Chats').doc(id).id;
    return customProfileFieldStream(usersCol.doc(ContactId).id);
  }

  Stream<List<StatusModel>> statusDataStream(String userId) {
    FirebaseFirestore instance = FirebaseFirestore.instance;
    CollectionReference usersCol = instance.collection('User');
    DocumentReference userDoc = usersCol.doc(userId);
    final snapshots = userDoc.collection('Status').snapshots();
    return snapshots.map((event) {
      final docs = event.docs;
      List<StatusModel> status = [];
      docs.forEach((element) {
        final value = StatusModel.fromJson(element.data(), id: element.id);
        status.add(value);
      });
      if (userId.isMe && status.isNotEmpty)
        status.forEach((element) {
          if (DateTime.now()
                  .difference(
                    DateTime.fromMillisecondsSinceEpoch(element.TimeStamp),
                  )
                  .inHours >
              24)
            userDoc.collection('Status').doc(element.id).delete();
        });
      status.sort(
        (a, b) => DateTime.fromMillisecondsSinceEpoch(
          a.TimeStamp,
        ).compareTo(DateTime.fromMillisecondsSinceEpoch(b.TimeStamp)),
      );
      return status;
    });
  }

  Stream<List<StickersModel>> stickerStream() {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    CollectionReference userCol = FirebaseFirestore.instance.collection('User');
    return userCol.doc(uid).collection('Stickers').snapshots().map((event) {
      List<QueryDocumentSnapshot<Map<String, dynamic>>> data = event.docs;
      List<StickersModel> stickers = [];
      data.forEach((element) {
        stickers.add(StickersModel.fromJson(element.data()));
      });
      return stickers;
    });
  }

  Stream<QuerySnapshot> FriendsStream() {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('User')
        .doc(uid)
        .collection('Friends')
        .snapshots();
  }

  void _checkIsSeen(MessagesModel msg, String contactId, bool inChat) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    if (msg.SenderId != uid && inChat) {
      Map data = {'uid': uid, 'timestamp': timestamp};
      if (msg.SeenId.every((element) => element['uid'] != uid)) {
        msg.SeenId.add(data);
        FirebaseFirestore instance = FirebaseFirestore.instance;
        CollectionReference userCol = instance.collection('User');
        CollectionReference senderCol = userCol.doc(uid).collection('Chats');
        final receiverCol = userCol.doc(contactId).collection('Chats');
        final senderMsgCol = senderCol.doc(contactId).collection('Messages');
        final receiverMsgCol = receiverCol.doc(uid).collection('Messages');

        senderMsgCol.doc(msg.messageId).update({"SeenId": msg.SeenId});
        receiverMsgCol.doc(msg.messageId).update({"SeenId": msg.SeenId});
        print(msg.SeenId);
        print('object');
      }
    }
  }

  void _checkIsDelivered(MessagesModel msg, String contactId) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    if (msg.SenderId != uid) {
      Map data = {'uid': uid, 'timestamp': timestamp};
      if (msg.DeliveredId.every((element) => element['uid'] != uid)) {
        msg.DeliveredId.add(data);
        FirebaseFirestore instance = FirebaseFirestore.instance;
        CollectionReference userCol = instance.collection('User');
        CollectionReference senderCol = userCol.doc(uid).collection('Chats');
        final receiverCol = userCol.doc(contactId).collection('Chats');
        final senderMsgCol = senderCol.doc(contactId).collection('Messages');
        final receiverMsgCol = receiverCol.doc(uid).collection('Messages');

        senderMsgCol.doc(msg.messageId).update({
          "DeliveredId": msg.DeliveredId,
        });
        receiverMsgCol.doc(msg.messageId).update({
          "DeliveredId": msg.DeliveredId,
        });
        print(msg.DeliveredId);
        print('object');
      }
    }
  }

  String _generateId() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure(); // يولد أرقام عشوائية آمنة
    return List.generate(20, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  void recordPlay(MessagesModel msg) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    if (!msg.SenderId.isMe) {
      Map data = {'uid': uid, 'timestamp': timestamp};
      if (msg.Listen!.every((element) => element['uid'] != uid)) {
        msg.Listen!.add(data);
        FirebaseFirestore instance = FirebaseFirestore.instance;
        CollectionReference userCol = instance.collection('User');
        final senderCol = userCol.doc(msg.SenderId).collection('Chats');
        final receiverCol = userCol.doc(msg.ReceiverId).collection('Chats');
        final senderMsgCol = senderCol
            .doc(msg.ReceiverId)
            .collection('Messages');
        final receiverMsgCol = receiverCol
            .doc(msg.SenderId)
            .collection('Messages');

        senderMsgCol.doc(msg.messageId).update({"Listen": msg.Listen});
        receiverMsgCol.doc(msg.messageId).update({"Listen": msg.Listen});

        print('object');
      }
    }
  }

  void tokenIdentified(String token) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final docRef = FirebaseFirestore.instance.collection('User').doc(uid);
      final snapshot = await docRef.get();

      final data = snapshot.data() as Map<String, dynamic>;
      List tokens = (data["Tokens"] ?? []).cast<String>();

      if (!tokens.contains(token)) {
        tokens.add(token);
        await docRef.update({"Tokens": tokens});
      }
    } catch (e) {
      print("❌ Error saving token: $e");
    }
  }

  Future<AccountModel?> getAccountById(String uid) async {
    FirebaseFirestore instance = FirebaseFirestore.instance;
    CollectionReference userCol = instance.collection('User');
    final doc = await userCol.doc(uid).get();
    if (doc.exists) {
      return AccountModel.fromJson(
        json.decode(json.encode(doc.data()!)),
        id: doc.id,
      );
    }
    return null;
  }
}
