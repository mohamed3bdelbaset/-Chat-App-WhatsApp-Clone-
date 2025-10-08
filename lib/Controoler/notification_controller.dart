import 'dart:convert';

import 'package:chat_app/Controoler/firestor_controller.dart';
import 'package:chat_app/Model/account_model.dart';
import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Screen/contact_screen.dart';
import 'package:chat_app/Screen/call_screen.dart';
import 'package:chat_app/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse details) {
  print("🔹 Background Action ID: ${details.actionId}");
}

class NotificationController {
  static final NotificationController instance =
      NotificationController._internal();
  NotificationController._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> sendNotifications(
    MessagesModel msg,
    AccountModel sender,
    List reciverTokens,
  ) async {
    try {
      String accessToken = await _getFcmToken();
      final url = Uri.parse(
        'https://fcm.googleapis.com/v1/projects/whatsappclone-99208/messages:send',
      );
      for (String token in reciverTokens) {
        final body = {
          "message": {
            "token": token,
            "notification": {"title": sender.name, "body": msg.Text},
            "android": {
              "priority": "high", // small letters
              "notification": {"sound": "default"},
            },
            "data": {"senderId": sender.id.toString()},
          },
        };

        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode(body),
        );

        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> sendCallNotification(
    List reciverTokens,
    AccountModel sender,
    String roomId,
  ) async {
    try {
      String accessToken = await _getFcmToken();
      final url = Uri.parse(
        'https://fcm.googleapis.com/v1/projects/whatsappclone-99208/messages:send',
      );
      for (String token in reciverTokens) {
        final body = {
          "message": {
            "token": token,
            "data": {
              "caller": json.encode(AccountModel.toJson(sender)),
              "roomId": roomId,
            },
          },
        };
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode(body),
        );
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> initLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      onDidReceiveNotificationResponse: (details) async {
        print("🔹 Action ID: ${details.actionId}");
        print("🔹 Notification ID: ${details.id}");

        if (details.actionId == 'ANSWER_CALL') {
          print("📞 المستخدم رد على المكالمة");
          final payload = json.decode(details.payload!);
          AccountModel caller = AccountModel.fromJson(payload['caller']);
          String roomId = payload['roomId']; // ✅ هنا الصح

          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder:
                  (context) => Call_screen(contact: caller, roomId: roomId),
            ),
          );
          // إزالة الإشعار
          await _flutterLocalNotificationsPlugin.cancel(details.id!);
        } else if (details.actionId == 'DECLINE_CALL') {
          print("❌ المستخدم رفض المكالمة");

          await _flutterLocalNotificationsPlugin.cancel(details.id!);
        }
      },
    );
  }

  void _showNotification(RemoteMessage msg) {
    const NotificationDetails generalNotificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'channelId',
        'Messages Notification',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    _flutterLocalNotificationsPlugin.show(
      msg.messageId.hashCode, // رقم فريد
      msg.notification!.title, // العنوان
      msg.notification!.body, // المحتوى
      generalNotificationDetails,
      payload: msg.data['senderId'],
    );
  }

  void _showCallNotification(AccountModel caller, String roomId) {
    const NotificationDetails generalNotificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'channelId2',
        'Calls Notification',
        importance: Importance.high,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.call,
        enableVibration: true,
        ongoing: true,
        sound: RawResourceAndroidNotificationSound('whatsapp_ringtone'),
        autoCancel: false, // 👈 ما يتلغي إلا بالكود
        actions: [
          AndroidNotificationAction(
            'ANSWER_CALL',
            'ANSWER',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'DECLINE_CALL',
            'DECLINE',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
    );

    _flutterLocalNotificationsPlugin
        .show(
          roomId.hashCode,
          caller.name,
          'WhatsApp Audio...',
          generalNotificationDetails,
          payload: json.encode({
            "caller": AccountModel.toJson(caller),
            "roomId": roomId,
          }),
        )
        .then((value) {
          Future.delayed(
            Duration(seconds: 25),
            () async =>
                await _flutterLocalNotificationsPlugin.cancel(roomId.hashCode),
          );
        });
  }

  void setupFCMListeners(BuildContext context) {
    // ✅ 1. عندما يتم فتح التطبيق من إشعار بعد الإغلاق الكامل
    FirebaseMessaging.instance.getInitialMessage().then((message) async {
      if (message != null) {
        onNotificationClick(context, message);
        print('✅ إشعار أثناء التشغيل: ${message.notification?.title}1');
      }
    });

    // ✅ 2. عندما يكون التطبيق في الخلفية وتم الضغط على الإشعار
    FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      onNotificationClick(context, message);
      print('✅ إشعار أثناء التشغيل: ${message.notification?.title}2');
    });

    // ✅ 3. عندما يصل إشعار والتطبيق مفتوح (foreground)
    FirebaseMessaging.onMessage.listen((message) async {
      if (message.data.containsKey('caller')) {
        AccountModel caller = AccountModel.fromJson(
          json.decode(message.data['caller']),
        );
        _showCallNotification(caller, message.data['roomId']);
      } else {
        message.showNotification();
      }
      print('✅ إشعار أثناء التشغيل: ${message.notification?.title}3');
    });

    // ✅ حفظ التوكن الحالي
    FirebaseMessaging.instance.getToken().then((token) {
      if (token != null) {
        FirestorController.instance.tokenIdentified(token);
        print('🔑 Initial Token: $token');
      }
    });

    // 🔄 عند تحديث التوكن
    // FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    //   FirestorController.instance.tokenIdentified(newToken);
    //   print('🔁 Token refreshed: $newToken');
    // });
  }

  void onNotificationClick(BuildContext context, RemoteMessage message) async {
    final contactData = await FirestorController.instance.getAccountById(
      message.data['senderId'],
    );
    if (contactData != null)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Contact_screen(contactData: contactData),
          ),
        );
      });
  }

  Future<String> _getFcmToken() async {
    const scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
    final jsonString = await rootBundle.loadString(
      'assets/credentials/service_account.json',
    );
    final credentials = ServiceAccountCredentials.fromJson(
      json.decode(jsonString),
    );

    final client = await clientViaServiceAccount(credentials, scopes);
    return client.credentials.accessToken.data;
  }
}

extension RemoteMessageHelper on RemoteMessage {
  void showNotification() {
    if (notification == null) return;
    NotificationController.instance._showNotification(this);
  }
}
