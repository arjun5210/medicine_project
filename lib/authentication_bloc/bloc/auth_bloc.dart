import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:noviindusproject/repository/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<AuthEvent>((event, emit) {
      // TODO: implement event handler
    });
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final token = await repository.login(event.username, event.password);
        emit(AuthSuccess(token));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });
  }
}
