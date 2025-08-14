import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/chat_repository.dart';
import '../models/chat_model.dart';

abstract class ChatListEvent {}

class FetchChats extends ChatListEvent {
  final String userId;
  FetchChats(this.userId);
}

abstract class ChatListState {}

class ChatListInitial extends ChatListState {}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<ChatModel> chats;
  ChatListLoaded(this.chats);
}

class ChatListError extends ChatListState {
  final String error;
  ChatListError(this.error);
}

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRepository chatRepository;
  ChatListBloc(this.chatRepository) : super(ChatListInitial()) {
    on<FetchChats>((event, emit) async {
      emit(ChatListLoading());
      try {
        final chats = await chatRepository.fetchUserChats(event.userId);
        emit(ChatListLoaded(chats));
      } catch (e) {
        emit(ChatListError(e.toString()));
      }
    });
  }
}
