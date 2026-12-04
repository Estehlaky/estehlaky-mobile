import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';

void main() {
  group('RegisterResponseModel Tests', () {
    const tSuccess = true;
    const tStatusCode = 200;
    const tMessage = 'Registration successful';

    test('should create response model with null data', () {
      // Arrange & Act
      const result = RegisterResponseModel(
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

    test('should convert JSON to response model with null data', () {
      // Arrange
      final json = {
        'data': null,
        'success': tSuccess,
        'statusCode': tStatusCode,
        'message': tMessage,
      };

      // Act
      final result = RegisterResponseModel.fromJson(json);

      // Assert
      expect(result.data, isNull);
      expect(result.success, tSuccess);
      expect(result.statusCode, tStatusCode);
      expect(result.message, tMessage);
    });

    test('should convert response model to JSON', () {
      // Arrange
      const response = RegisterResponseModel(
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
      const response = RegisterResponseModel(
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
