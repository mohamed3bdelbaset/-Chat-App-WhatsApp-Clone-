import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/States/values_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ValuesController extends Cubit<ValuesStates> {
  ValuesController() : super(InitialVlaueState()) {
    selectedMsgs.clear();
  }

  List<MessagesModel> selectedMsgs = [];

  void addValue(MessagesModel msg) {
    // print(value);
    selectedMsgs.add(msg);
    emit(changeValueState(selectedMsgs));
  }

  void removeValue(MessagesModel msg) {
    // print(value);
    selectedMsgs.removeWhere((element) {
      return element.messageId == msg.messageId;
    });
    emit(changeValueState(selectedMsgs));
  }

  void clearAllValue() {
    // print(value);
    selectedMsgs.clear();
    emit(changeValueState(selectedMsgs));
  }
}
