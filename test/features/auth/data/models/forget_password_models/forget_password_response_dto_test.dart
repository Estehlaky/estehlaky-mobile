import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';

void main() {
  group('ForgetPasswordResponseDto Tests', () {
    const tSuccess = true;
    const tStatusCode = 200;
    const tMessage = 'Operation completed successfully.';

    test('should create response DTO with all fields', () {
      // Arrange & Act
      const result = ForgetPasswordResponseDto(
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Assert
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });

    test('should create response DTO with null message', () {
      // Arrange & Act
      const result = ForgetPasswordResponseDto(
        success: tSuccess,
        statusCode: tStatusCode,
        message: null,
      );

      // Assert
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, isNull);
    });

    test('should convert JSON to response DTO', () {
      // Arrange
      final json = {
        'success': tSuccess,
        'statusCode': tStatusCode,
        'message': tMessage,
      };

      // Act
      final result = ForgetPasswordResponseDto.fromJson(json);

      // Assert
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });

    test('should convert response DTO to JSON', () {
      // Arrange
      const response = ForgetPasswordResponseDto(
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Act
      final result = response.toJson();

      // Assert
      expect(result, {
        'success': tSuccess,
        'statusCode': tStatusCode,
        'message': tMessage,
      });
    });

    test('should handle null message when converting JSON', () {
      // Arrange
      final json = {'success': false, 'statusCode': 400, 'message': null};

      // Act
      final result = ForgetPasswordResponseDto.fromJson(json);

      // Assert
      expect(result.success, isFalse);
      expect(result.statusCode, 400);
      expect(result.message, isNull);
    });
  });
}
