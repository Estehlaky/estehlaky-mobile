import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/register_use_case.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class RegisterCubit extends Cubit<RegisterState> {
  final RegisterUseCase _registerUseCase;

  RegisterCubit(this._registerUseCase) : super(RegisterState.initial());

  Future<void> register({
    required String email,
    required String password,
    required String phone,
    required String fullName,
    required String language,
  }) async {
    emit(state.copyWith(register: BaseState<RegisterResponseEntity>.loading()));

    try {
      final result = await _registerUseCase(
        RegisterRequestEntity(
          email: email,
          password: password,
          phone: phone,
          fullName: fullName,
          language: language,
        ),
      );

      switch (result) {
        case SuccessResponse<RegisterResponseEntity>():
          final response = result.data;

          if (response == null) {
            emit(
              state.copyWith(
                register: BaseState<RegisterResponseEntity>.error(
                  ApiErrorCode.general.name,
                ),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              register: BaseState<RegisterResponseEntity>.success(response),
            ),
          );

        case ErrorResponse<RegisterResponseEntity>():
          emit(
            state.copyWith(
              register: BaseState<RegisterResponseEntity>.error(
                result.errorMessage,
              ),
            ),
          );
      }
    } catch (e) {
      emit(
        state.copyWith(
          register: BaseState<RegisterResponseEntity>.error(
            ApiErrorCode.general.name,
          ),
        ),
      );
    }
  }

  void resetRegisterState() {
    emit(state.copyWith(register: BaseState<RegisterResponseEntity>.initial()));
  }
}
