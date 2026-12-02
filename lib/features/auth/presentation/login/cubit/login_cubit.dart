import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/login_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'login_state.dart';

@injectable
class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase _loginUseCase;

  LoginCubit(this._loginUseCase) : super(LoginState.initial());

  Future<void> login({
    required String? email,
    required String password,
    String? phone,
  }) async {
    emit(state.copyWith(login: BaseState<LoginResponseEntity>.loading()));

    try {
      final result = await _loginUseCase(
        LoginRequestEntity(email: email, phone: phone, password: password),
      );

      switch (result) {
        case SuccessResponse<LoginResponseEntity>():
          final response = result.data;

          if (response == null) {
            emit(
              state.copyWith(
                login: BaseState<LoginResponseEntity>.error(
                  'Login response is empty',
                ),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              login: BaseState<LoginResponseEntity>.success(response),
            ),
          );

        case ErrorResponse<LoginResponseEntity>():
          emit(
            state.copyWith(
              login: BaseState<LoginResponseEntity>.error(result.errorMessage),
            ),
          );
      }
    } catch (e) {
      emit(
        state.copyWith(
          login: BaseState<LoginResponseEntity>.error(e.toString()),
        ),
      );
    }
  }

  void resetLoginState() {
    emit(state.copyWith(login: BaseState<LoginResponseEntity>.initial()));
  }
}
