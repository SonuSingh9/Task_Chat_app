import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'models/user_model.dart';
import 'services/api_service.dart';
import 'repositories/user_repository.dart';
import 'repositories/chat_repository.dart';
import 'repositories/message_repository.dart';
import 'viewmodels/login_bloc.dart';
import 'viewmodels/chat_list_bloc.dart';
import 'viewmodels/chat_detail_bloc.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'views/chat_view.dart';

void main() {
  final apiService = ApiService();
  runApp(MyApp(apiService: apiService));
}

class MyApp extends StatelessWidget {
  final ApiService apiService;
  MyApp({required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<UserRepository>(create: (_) => UserRepository()),
        RepositoryProvider<ChatRepository>(create: (_) => ChatRepository()),
        RepositoryProvider<MessageRepository>(
            create: (_) => MessageRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LoginBloc>(
              create: (context) => LoginBloc(context.read<UserRepository>())),
          BlocProvider<ChatListBloc>(
              create: (context) =>
                  ChatListBloc(context.read<ChatRepository>())),
          BlocProvider<ChatDetailBloc>(
              create: (context) =>
                  ChatDetailBloc(context.read<MessageRepository>())),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Chat App',
          initialRoute: '/',
          routes: {
            '/': (context) => LoginView(),
            '/home': (context) {
              final user =
                  ModalRoute.of(context)!.settings.arguments as UserModel;
              BlocProvider.of<ChatListBloc>(context).add(FetchChats(user.id));
              return HomeView(user: user);
            },
            '/chat': (context) {
              final args = ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
              final chat = args['chat'];
              final senderId = args['senderId'];
              return ChatView(chat: chat, senderId: senderId);
            },
          },
        ),
      ),
    );
  }
}
