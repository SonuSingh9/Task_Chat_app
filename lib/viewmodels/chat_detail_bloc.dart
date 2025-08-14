import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/message_repository.dart';
import '../models/message_model.dart';

abstract class ChatDetailEvent {}

class FetchMessages extends ChatDetailEvent {
  final String chatId;
  FetchMessages(this.chatId);
}

class SendMessageEvent extends ChatDetailEvent {
  final Map<String, dynamic> messageBody;
  SendMessageEvent(this.messageBody);
}

abstract class ChatDetailState {}

class ChatDetailInitial extends ChatDetailState {}

class ChatDetailLoading extends ChatDetailState {}

class ChatDetailLoaded extends ChatDetailState {
  final List<MessageModel> messages;
  ChatDetailLoaded(this.messages);
}

class ChatDetailError extends ChatDetailState {
  final String error;
  ChatDetailError(this.error);
}

class MessageSent extends ChatDetailState {}

class ChatDetailBloc extends Bloc<ChatDetailEvent, ChatDetailState> {
  final MessageRepository messageRepository;
  ChatDetailBloc(this.messageRepository) : super(ChatDetailInitial()) {
    on<FetchMessages>((event, emit) async {
      emit(ChatDetailLoading());
      try {
        final messages = await messageRepository.fetchMessages(event.chatId);
        emit(ChatDetailLoaded(messages));
      } catch (e) {
        emit(ChatDetailError(e.toString()));
      }
    });
    on<SendMessageEvent>((event, emit) async {
      final body = event.messageBody;
      try {
        await messageRepository.sendMessage(
          chatId: body['chatId'],
          senderId: body['senderId'],
          content: body['content'],
          messageType: body['messageType'] ?? 'text',
          fileUrl: body['fileUrl'] ?? '',
        );
      } catch (e) {
        emit(ChatDetailError('Failed to send message. Please try again.'));
        return;
      }

      try {
        final messages = await messageRepository.fetchMessages(body['chatId']);
        emit(ChatDetailLoaded(messages));
      } catch (e) {
        emit(ChatDetailError('Failed to load messages.'));
      }
    });
  }
}
