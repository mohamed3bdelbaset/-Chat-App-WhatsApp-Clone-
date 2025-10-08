import 'package:chat_app/Model/messages_model.dart';

abstract class ValuesStates {}

class InitialVlaueState extends ValuesStates {}

class changeValueState extends ValuesStates {
  List<MessagesModel> messages;
  changeValueState(this.messages);
}
