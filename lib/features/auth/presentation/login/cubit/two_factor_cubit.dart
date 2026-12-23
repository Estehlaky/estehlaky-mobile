import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/verify_two_factor_use_case.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'two_factor_state.dart';

@injectable
class TwoFactorCubit extends Cubit<TwoFactorState> {
  final VerifyTwoFactorUseCase _verifyTwoFactorUseCase;

  TwoFactorCubit(this._verifyTwoFactorUseCase)
    : super(TwoFactorState.initial());

  Future<void> verifyTwoFactor({
    required String? email,
    String? phone,
    required String twoFactorCode,
    required String challengeId,
  }) async {
    if (state.verification.isLoading) return;

    emit(
      state.copyWith(verification: BaseState<LoginResponseEntity>.loading()),
    );

    try {
      final result = await _verifyTwoFactorUseCase(
        TwoFactorRequestEntity(
          email: email,
          phone: phone,
          twoFactorCode: twoFactorCode,
          challengeId: challengeId,
        ),
      );

      switch (result) {
        case SuccessResponse<LoginResponseEntity>():
          final response = result.data;

          if (response == null) {
            emit(
              state.copyWith(
                verification: BaseState<LoginResponseEntity>.error(
                  ApiErrorCode.general.name,
                ),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              verification: BaseState<LoginResponseEntity>.success(response),
            ),
          );

        case ErrorResponse<LoginResponseEntity>():
          emit(
            state.copyWith(
              verification: BaseState<LoginResponseEntity>.error(
                result.errorMessage,
              ),
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('TWO FACTOR ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      emit(
        state.copyWith(
          verification: BaseState<LoginResponseEntity>.error(
            ApiErrorCode.general.name,
          ),
        ),
      );
    }
  }

  void resetState() {
    emit(
      state.copyWith(verification: BaseState<LoginResponseEntity>.initial()),
    );
  }
}
