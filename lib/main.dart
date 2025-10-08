import 'package:chat_app/Controoler/navigation_controller.dart';
import 'package:chat_app/Controoler/notification_controller.dart';
import 'package:chat_app/Controoler/overlay_controller.dart';
import 'package:chat_app/Controoler/values_controller.dart';
import 'package:chat_app/Screen/homepage.dart';
import 'package:chat_app/Screen/intro_screen.dart';
import 'package:chat_app/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_kit/media_kit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zego_uikit/zego_uikit.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.data.containsKey('caller')) message.showNotification();
  print('🔄 تم استقبال إشعار في الخلفية: ${message.notification?.title}4');
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kikiipsvevbylxjhgtja.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtpa2lpcHN2ZXZieWx4amhndGphIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTA4MDQzODcsImV4cCI6MjA2NjM4MDM4N30.jl6WHEZXK4ZlmAvYyT3DqkUAswhsnZO7uJ8LcNvfVRc',
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await NotificationController.instance.initLocalNotifications();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await ZegoUIKit().init(
    appID: 582025430,
    appSign: '81d94150b6ee902a2c7487a94c9c66b6c9478512c610d8f4af26b3c39921a173',
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MyApp(), // Wrap your app
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => Navigationcontroller()),
        BlocProvider(create: (context) => ValuesController()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        builder:
            (context, child) => AnimatedBuilder(
              animation: callOverlayController,
              builder: (_, __) {
                return Column(
                  children: [
                    if (callOverlayController.isVisible)
                      callOverlayController.callWidget(context),
                    Expanded(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: callOverlayController.isVisible,
                        child: child!,
                      ),
                    ),
                  ],
                );
              },
            ),

        home: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return HomePage();
            } else {
              return Intro_screen();
            }
          },
        ),
      ),
    );
  }
}
