import 'package:chat_app/Screen/Chats_screen.dart';
import 'package:chat_app/Screen/calls_screen.dart';
import 'package:chat_app/Screen/connection_screen.dart';
import 'package:chat_app/Screen/setting_screen.dart';
import 'package:chat_app/Screen/status_screen.dart';
import 'package:chat_app/States/navigation_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Navigationcontroller extends Cubit<Navigationstates> {
  Navigationcontroller() : super(NavigationChangeState(3, Chats_scrren()));
  List screens = [
    Status_scrren(),
    Calls_scrren(),
    Connections_scrren(),
    Chats_scrren(),
    Setting_scrren(),
  ];

  void move(int index) {
    emit(NavigationChangeState(index, screens[index]));
  }
}
