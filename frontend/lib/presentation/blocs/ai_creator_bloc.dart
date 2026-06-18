import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Events
abstract class AICreatorEvent extends Equatable {
  const AICreatorEvent();
  @override
  List<Object> get props => [];
}

class GeneratePost extends AICreatorEvent {
  final String topic;
  final String tone;
  final String dialect;
  final String platform;

  const GeneratePost({
    required this.topic,
    required this.tone,
    required this.dialect,
    required this.platform,
  });

  @override
  List<Object> get props => [topic, tone, dialect, platform];
}

// States
abstract class AICreatorState extends Equatable {
  const AICreatorState();
  @override
  List<Object> get props => [];
}

class AICreatorInitial extends AICreatorState {}
class AICreatorLoading extends AICreatorState {}
class AICreatorSuccess extends AICreatorState {
  final String content;
  final List<String> hashtags;
  
  const AICreatorSuccess(this.content, this.hashtags);
  
  @override
  List<Object> get props => [content, hashtags];
}
class AICreatorError extends AICreatorState {
  final String message;
  const AICreatorError(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class AICreatorBloc extends Bloc<AICreatorEvent, AICreatorState> {
  AICreatorBloc() : super(AICreatorInitial()) {
    on<GeneratePost>((event, emit) async {
      emit(AICreatorLoading());
      try {
        final url = Uri.parse('http://localhost:5186/api/ai/generate');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'topic': event.topic,
            'tone': event.tone,
            'dialect': event.dialect,
            'platform': event.platform,
          }),
        );

        if (response.statusCode == 200) {
          // Decode utf8 so Arabic characters are not garbled
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          final content = data['content'] as String;
          final hashtags = (data['hashtags'] as List).map((e) => e.toString()).toList();
          emit(AICreatorSuccess(content, hashtags));
        } else {
          emit(AICreatorError('Failed to generate post: ${response.statusCode} - ${response.body}'));
        }
      } catch (e) {
        emit(AICreatorError('Network Error: Make sure Backend and AI services are running.\n$e'));
      }
    });
  }
}
