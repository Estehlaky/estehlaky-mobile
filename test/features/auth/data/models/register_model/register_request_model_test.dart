import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';

void main() {
  group('RegisterRequestModel Tests', () {
    const tEmail = 'test@example.com';
    const tPassword = 'Password@123';
    const tPhone = '01000000000';
    const tFullName = 'Hesham Mohamed';
    const tLanguage = 'en';
    const tDeviceId = 'test-device-id';

    test('should create request model with all fields', () {
      // Arrange & Act
      const result = RegisterRequestModel(
        email: tEmail,
        password: tPassword,
        phone: tPhone,
        fullName: tFullName,
        language: tLanguage,
        deviceId: tDeviceId,
      );

      // Assert
      expect(result.email, tEmail);
      expect(result.password, tPassword);
      expect(result.phone, tPhone);
      expect(result.fullName, tFullName);
      expect(result.language, tLanguage);
      expect(result.deviceId, tDeviceId);
    });

    test('should create request model with null deviceId', () {
      // Arrange & Act
      const result = RegisterRequestModel(
        email: tEmail,
        password: tPassword,
        phone: tPhone,
        fullName: tFullName,
        language: tLanguage,
        deviceId: null,
      );

      // Assert
      expect(result.email, tEmail);
      expect(result.password, tPassword);
      expect(result.phone, tPhone);
      expect(result.fullName, tFullName);
      expect(result.language, tLanguage);
      expect(result.deviceId, isNull);
    });

    test('should convert request model to JSON', () {
      // Arrange
      const request = RegisterRequestModel(
        email: tEmail,
        password: tPassword,
        phone: tPhone,
        fullName: tFullName,
        language: tLanguage,
        deviceId: tDeviceId,
      );

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {
        'email': tEmail,
        'password': tPassword,
        'phone': tPhone,
        'fullName': tFullName,
        'language': tLanguage,
        'deviceId': tDeviceId,
      });
    });

    test('should convert request model to JSON with null deviceId', () {
      // Arrange
      const request = RegisterRequestModel(
        email: tEmail,
        password: tPassword,
        phone: tPhone,
        fullName: tFullName,
        language: tLanguage,
        deviceId: null,
      );

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {
        'email': tEmail,
        'password': tPassword,
        'phone': tPhone,
        'fullName': tFullName,
        'language': tLanguage,
        'deviceId': null,
      });
    });

    test('should convert JSON to request model', () {
      // Arrange
      final json = {
        'email': tEmail,
        'password': tPassword,
        'phone': tPhone,
        'fullName': tFullName,
        'language': tLanguage,
        'deviceId': tDeviceId,
      };

      // Act
      final result = RegisterRequestModel.fromJson(json);

      // Assert
      expect(result.email, tEmail);
      expect(result.password, tPassword);
      expect(result.phone, tPhone);
      expect(result.fullName, tFullName);
      expect(result.language, tLanguage);
      expect(result.deviceId, tDeviceId);
    });
  });
}
