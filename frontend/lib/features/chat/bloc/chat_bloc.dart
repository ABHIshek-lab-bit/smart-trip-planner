import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:smart_trip_planner/features/chat/data/chat_repository.dart';

// Events
abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object> get props => [];
}

class LoadChatMessages extends ChatEvent {
  final int tripId;
  const LoadChatMessages(this.tripId);
  @override
  List<Object> get props => [tripId];
}

class SendChatMessage extends ChatEvent {
  final int tripId;
  final String message;
  const SendChatMessage(this.tripId, this.message);
  @override
  List<Object> get props => [tripId, message];
}

// States
abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<Map<String, dynamic>> messages;
  const ChatLoaded(this.messages);
  @override
  List<Object> get props => [messages];
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;

  ChatBloc(this._chatRepository) : super(ChatInitial()) {
    on<LoadChatMessages>(_onLoadChatMessages);
    on<SendChatMessage>(_onSendChatMessage);
  }

  Future<void> _onLoadChatMessages(
      LoadChatMessages event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    try {
      final messages = await _chatRepository.getMessages(event.tripId);
      emit(ChatLoaded(messages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendChatMessage(
      SendChatMessage event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.sendMessage(event.tripId, event.message);
      // Reload messages after sending
      add(LoadChatMessages(event.tripId));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }
}
