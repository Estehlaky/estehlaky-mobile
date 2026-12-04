import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';

void main() {
  group('LoginRequestModel Tests', () {
    const tEmail = 'test@example.com';
    const tPhone = '01000000000';
    const tPassword = 'Password@123';
    const tDeviceId = 'test-device-id';

    test('should create request model with email and all fields', () {
      // Arrange & Act
      const result = LoginRequestModel(
        email: tEmail,
        phone: tPhone,
        password: tPassword,
        deviceId: tDeviceId,
      );

      // Assert
      expect(result.email, tEmail);
      expect(result.phone, tPhone);
      expect(result.password, tPassword);
      expect(result.deviceId, tDeviceId);
    });

    test('should create request model with phone and null email', () {
      // Arrange & Act
      const result = LoginRequestModel(
        email: null,
        phone: tPhone,
        password: tPassword,
        deviceId: tDeviceId,
      );

      // Assert
      expect(result.email, isNull);
      expect(result.phone, tPhone);
      expect(result.password, tPassword);
      expect(result.deviceId, tDeviceId);
    });

    test('should create request model with null optional fields', () {
      // Arrange & Act
      const result = LoginRequestModel(
        email: tEmail,
        phone: null,
        password: tPassword,
        deviceId: null,
      );

      // Assert
      expect(result.email, tEmail);
      expect(result.phone, isNull);
      expect(result.password, tPassword);
      expect(result.deviceId, isNull);
    });

    test('should convert request model to JSON', () {
      // Arrange
      const request = LoginRequestModel(
        email: tEmail,
        phone: tPhone,
        password: tPassword,
        deviceId: tDeviceId,
      );

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {
        'email': tEmail,
        'phone': tPhone,
        'password': tPassword,
        'deviceId': tDeviceId,
      });
    });

    test('should convert request model to JSON with null optional fields', () {
      // Arrange
      const request = LoginRequestModel(
        email: tEmail,
        phone: null,
        password: tPassword,
        deviceId: null,
      );

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {
        'email': tEmail,
        'phone': null,
        'password': tPassword,
        'deviceId': null,
      });
    });

    test('should convert JSON to request model', () {
      // Arrange
      final json = {
        'email': tEmail,
        'phone': tPhone,
        'password': tPassword,
        'deviceId': tDeviceId,
      };

      // Act
      final result = LoginRequestModel.fromJson(json);

      // Assert
      expect(result.email, tEmail);
      expect(result.phone, tPhone);
      expect(result.password, tPassword);
      expect(result.deviceId, tDeviceId);
    });
  });
}
