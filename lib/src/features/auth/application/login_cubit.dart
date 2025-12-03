import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  final _supabase = Supabase.instance.client;

  void toggleRememberMe(bool newValue) {
    emit(state.copyWith(isRememberMeChecked: newValue));
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(status: LoginStatus.loading));
    try {
      final authResponse = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user != null) {
        emit(state.copyWith(status: LoginStatus.success));
      } else {
        emit(state.copyWith(
            status: LoginStatus.error,
            errorMessage: 'Error de inicio de sesión desconocido.'));
      }
    } on AuthException catch (e) {
      emit(state.copyWith(status: LoginStatus.error, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(
          status: LoginStatus.error,
          errorMessage: 'Un error inesperado ha ocurrido: ${e.toString()}'));
    }
  }
}
