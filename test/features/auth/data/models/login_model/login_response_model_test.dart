import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';

void main() {
  group('LoginResponseModel Tests', () {
    const tSuccess = true;
    const tStatusCode = 200;
    const tMessage = 'Login successful';

    test('should create response model with all required fields', () {
      // Arrange & Act
      const result = LoginResponseModel(
        data: null,
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Assert
      expect(result.data, isNull);
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });

    test('should create response model with null data', () {
      // Arrange & Act
      const result = LoginResponseModel(
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Assert
      expect(result.data, isNull);
      expect(result.success, isTrue);
      expect(result.statusCode, 200);
      expect(result.message, tMessage);
    });

    test('should convert JSON to response model', () {
      // Arrange
      final json = {
        'data': null,
        'success': tSuccess,
        'statusCode': tStatusCode,
        'message': tMessage,
      };

      // Act
      final result = LoginResponseModel.fromJson(json);

      // Assert
      expect(result.data, isNull);
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });

    test('should convert response model to JSON', () {
      // Arrange
      const response = LoginResponseModel(
        data: null,
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Act
      final result = response.toJson();

      // Assert
      expect(result, {
        'data': null,
        'success': tSuccess,
        'statusCode': tStatusCode,
        'message': tMessage,
      });
    });

    test('should convert response model to entity', () {
      // Arrange
      const response = LoginResponseModel(
        data: null,
        success: tSuccess,
        statusCode: tStatusCode,
        message: tMessage,
      );

      // Act
      final result = response.toEntity();

      // Assert
      expect(result.data, isNull);
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });
  });
}
