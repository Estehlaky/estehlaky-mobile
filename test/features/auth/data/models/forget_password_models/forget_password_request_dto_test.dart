import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';

void main() {
  group('ForgetPasswordRequestDto Tests', () {
    const tEmail = 'test@example.com';
    const tPhone = '01000000000';

    test('should create request DTO with email and phone', () {
      // Arrange & Act
      const result = ForgetPasswordRequestDto(email: tEmail, phone: tPhone);

      // Assert
      expect(result.email, tEmail);
      expect(result.phone, tPhone);
    });

    test('should create request DTO with null phone', () {
      // Arrange & Act
      const result = ForgetPasswordRequestDto(email: tEmail, phone: null);

      // Assert
      expect(result.email, tEmail);
      expect(result.phone, isNull);
    });

    test('should convert request DTO to JSON', () {
      // Arrange
      const request = ForgetPasswordRequestDto(email: tEmail, phone: tPhone);

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {'email': tEmail, 'phone': tPhone});
    });

    test('should convert request DTO to JSON with null phone', () {
      // Arrange
      const request = ForgetPasswordRequestDto(email: tEmail, phone: null);

      // Act
      final result = request.toJson();

      // Assert
      expect(result, {'email': tEmail, 'phone': null});
    });
  });
}
