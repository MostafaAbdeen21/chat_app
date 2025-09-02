import 'package:chat_app/model/chat_model.dart';


abstract class ChatState{}

class ChatInitial extends ChatState{}

class ChatLoading extends ChatState{}

class ChatSuccess extends ChatState{
  final List<MessageModel> messages;

  ChatSuccess(this.messages);
}

class ChatFailure extends ChatState{
  final String error;
  ChatFailure(this.error);
}