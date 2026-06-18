import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class SocialAuthEvent extends Equatable {
  const SocialAuthEvent();
  @override
  List<Object> get props => [];
}

class ConnectPlatform extends SocialAuthEvent {
  final String platform;
  const ConnectPlatform(this.platform);
  @override
  List<Object> get props => [platform];
}

class FetchLinkedAccounts extends SocialAuthEvent {}

// States
abstract class SocialAuthState extends Equatable {
  const SocialAuthState();
  @override
  List<Object> get props => [];
}

class SocialAuthInitial extends SocialAuthState {}
class SocialAuthLoading extends SocialAuthState {}
class SocialAuthSuccess extends SocialAuthState {}
class SocialAuthError extends SocialAuthState {
  final String message;
  const SocialAuthError(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class SocialAuthBloc extends Bloc<SocialAuthEvent, SocialAuthState> {
  SocialAuthBloc() : super(SocialAuthInitial()) {
    on<ConnectPlatform>((event, emit) async {
      emit(SocialAuthLoading());
      try {
        // Simulate API call to get OAuth URL
        await Future.delayed(const Duration(seconds: 1));
        emit(SocialAuthSuccess());
      } catch (e) {
        emit(SocialAuthError(e.toString()));
      }
    });

    on<FetchLinkedAccounts>((event, emit) async {
      emit(SocialAuthLoading());
      try {
        // Simulate API call to fetch accounts
        await Future.delayed(const Duration(seconds: 1));
        emit(SocialAuthSuccess());
      } catch (e) {
        emit(SocialAuthError(e.toString()));
      }
    });
  }
}
