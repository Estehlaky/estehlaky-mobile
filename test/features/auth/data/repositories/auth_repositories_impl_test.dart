// import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
// import 'package:estehlaky/features/auth/data/repositories/auth_repositories_impl.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:mockito/annotations.dart';
// import 'package:mockito/mockito.dart';

// import 'package:estehlaky/config/base_response/base_response.dart';
// import 'package:estehlaky/config/device_id/device_id_services.dart';
// import 'package:estehlaky/config/session/session_service.dart';
// import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
// import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
// import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
// import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
// import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
// import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
// import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
// import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
// import 'package:estehlaky/features/auth/domain/entities/login_entities/login_data_entity.dart';
// import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
// import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
// import 'package:estehlaky/features/auth/domain/entities/register_entities/register_data_entity.dart';

// import 'auth_repositories_impl_test.mocks.dart';

// @GenerateMocks([
//   AuthRemoteDataSource,
//   SessionService,
//   DeviceIdService,
//   LoginResponseModel,
//   LoginResponseEntity,
//   LoginDataEntity,
//   RegisterResponseModel,
//   RegisterResponseEntity,
//   RegisterDataEntity,
//   ResetPasswordResponseDto,
// ])
// void main() {
//   late MockAuthRemoteDataSource mockRemoteDataSource;
//   late MockSessionService mockSessionService;
//   late MockDeviceIdService mockDeviceIdService;

//   late AuthRepositoryImpl repository;

//   const tDeviceId = 'test-device-id';
//   const tAccessToken = 'test-access-token';
//   const tRefreshToken = 'test-refresh-token';

//   setUp(() {
//     mockRemoteDataSource = MockAuthRemoteDataSource();
//     mockSessionService = MockSessionService();
//     mockDeviceIdService = MockDeviceIdService();

//     repository = AuthRepositoryImpl(
//       remoteDataSource: mockRemoteDataSource,
//       sessionService: mockSessionService,
//       deviceIdService: mockDeviceIdService,
//     );

//     when(mockDeviceIdService.getDeviceId()).thenAnswer((_) async => tDeviceId);

//     when(
//       mockSessionService.saveTokens(
//         token: anyNamed('token'),
//         refreshToken: anyNamed('refreshToken'),
//       ),
//     ).thenAnswer((_) async {});
//   });

//   // ============================================================
//   // LOGIN
//   // ============================================================

//   group('login', () {
//     const tParams = LoginRequestEntity(
//       email: 'test@example.com',
//       phone: null,
//       password: 'Password@123',
//     );

//     test(
//       'should return SuccessResponse and save tokens when login succeeds',
//       () async {
//         // Arrange
//         final mockResponse = MockLoginResponseModel();
//         final mockResponseEntity = MockLoginResponseEntity();
//         final mockLoginData = MockLoginDataEntity();

//         when(mockResponse.toEntity()).thenReturn(mockResponseEntity);

//         when(mockResponseEntity.data).thenReturn(mockLoginData);

//         when(mockLoginData.accessToken).thenReturn(tAccessToken);

//         when(mockLoginData.refreshToken).thenReturn(tRefreshToken);

//         when(mockRemoteDataSource.login(any))
//             .thenAnswer((_) async => mockResponse);

//         // Act
//         final result = await repository.login(tParams);

//         // Assert
//         expect(result, isA<SuccessResponse<LoginResponseEntity>>());

//         final captured = verify(mockRemoteDataSource.login(captureAny))
//             .captured;

//         final request = captured.first as LoginRequestModel;

//         expect(request.email, tParams.email);
//         expect(request.phone, tParams.phone);
//         expect(request.password, tParams.password);
//         expect(request.deviceId, tDeviceId);

//         verify(mockDeviceIdService.getDeviceId()).called(1);

//         verify(
//           mockSessionService.saveTokens(
//             token: tAccessToken,
//             refreshToken: tRefreshToken,
//           ),
//         ).called(1);
//       },
//     );

//     test(
//       'should return ErrorResponse when login response data is null',
//       () async {
//         // Arrange
//         final mockResponse = MockLoginResponseModel();
//         final mockResponseEntity = MockLoginResponseEntity();

//         when(mockResponse.toEntity()).thenReturn(mockResponseEntity);

//         when(mockResponseEntity.data).thenReturn(null);

//         when(mockRemoteDataSource.login(any))
//             .thenAnswer((_) async => mockResponse);

//         // Act
//         final result = await repository.login(tParams);

//         // Assert
//         expect(result, isA<ErrorResponse>());

//         verify(mockDeviceIdService.getDeviceId()).called(1);
//         verify(mockRemoteDataSource.login(any)).called(1);

//         verifyNever(
//           mockSessionService.saveTokens(
//             token: anyNamed('token'),
//             refreshToken: anyNamed('refreshToken'),
//           ),
//         );
//       },
//     );

//     test('should return ErrorResponse when login API call fails', () async {
//       // Arrange
//       when(mockRemoteDataSource.login(any))
//           .thenThrow(Exception('Server error'));

//       // Act
//       final result = await repository.login(tParams);

//       // Assert
//       expect(result, isA<ErrorResponse>());

//       verify(mockDeviceIdService.getDeviceId()).called(1);
//       verify(mockRemoteDataSource.login(any)).called(1);

//       verifyNever(
//         mockSessionService.saveTokens(
//           token: anyNamed('token'),
//           refreshToken: anyNamed('refreshToken'),
//         ),
//       );
//     });
//   });

//   // ============================================================
//   // REGISTER
//   // ============================================================

//   group('register', () {
//     const tParams = RegisterRequestEntity(
//       email: 'test@example.com',
//       password: 'Password@123',
//       phone: '01000000000',
//       fullName: 'Hesham Mohamed',
//       language: 'en',
//     );

//     test(
//       'should return SuccessResponse and save tokens when register succeeds',
//       () async {
//         // Arrange
//         final mockResponse = MockRegisterResponseModel();
//         final mockResponseEntity = MockRegisterResponseEntity();
//         final mockRegisterData = MockRegisterDataEntity();

//         when(mockResponse.toEntity()).thenReturn(mockResponseEntity);

//         when(mockResponseEntity.data).thenReturn(mockRegisterData);

//         when(mockRegisterData.accessToken).thenReturn(tAccessToken);

//         when(mockRegisterData.refreshToken).thenReturn(tRefreshToken);

//         when(mockRemoteDataSource.register(any))
//             .thenAnswer((_) async => mockResponse);

//         // Act
//         final result = await repository.register(tParams);

//         // Assert
//         expect(result, isA<SuccessResponse<RegisterResponseEntity>>());

//         final captured = verify(mockRemoteDataSource.register(captureAny))
//             .captured;

//         final request = captured.first as RegisterRequestModel;

//         expect(request.email, tParams.email);
//         expect(request.password, tParams.password);
//         expect(request.phone, tParams.phone);
//         expect(request.fullName, tParams.fullName);
//         expect(request.language, tParams.language);
//         expect(request.deviceId, tDeviceId);

//         verify(mockDeviceIdService.getDeviceId()).called(1);

//         verify(
//           mockSessionService.saveTokens(
//             token: tAccessToken,
//             refreshToken: tRefreshToken,
//           ),
//         ).called(1);
//       },
//     );

//     test(
//       'should return ErrorResponse when register response data is null',
//       () async {
//         // Arrange
//         final mockResponse = MockRegisterResponseModel();
//         final mockResponseEntity = MockRegisterResponseEntity();

//         when(mockResponse.toEntity()).thenReturn(mockResponseEntity);

//         when(mockResponseEntity.data).thenReturn(null);

//         when(mockRemoteDataSource.register(any))
//             .thenAnswer((_) async => mockResponse);

//         // Act
//         final result = await repository.register(tParams);

//         // Assert
//         expect(result, isA<ErrorResponse>());

//         verify(mockDeviceIdService.getDeviceId()).called(1);
//         verify(mockRemoteDataSource.register(any)).called(1);

//         verifyNever(
//           mockSessionService.saveTokens(
//             token: anyNamed('token'),
//             refreshToken: anyNamed('refreshToken'),
//           ),
//         );
//       },
//     );

//     test('should return ErrorResponse when register API call fails', () async {
//       // Arrange
//       when(mockRemoteDataSource.register(any))
//           .thenThrow(Exception('Server error'));

//       // Act
//       final result = await repository.register(tParams);

//       // Assert
//       expect(result, isA<ErrorResponse>());

//       verify(mockDeviceIdService.getDeviceId()).called(1);
//       verify(mockRemoteDataSource.register(any)).called(1);

//       verifyNever(
//         mockSessionService.saveTokens(
//           token: anyNamed('token'),
//           refreshToken: anyNamed('refreshToken'),
//         ),
//       );
//     });
//   });

//   // ============================================================
//   // FORGOT PASSWORD
//   // ============================================================

//   group('forgotPassword', () {
//     const tEmail = 'test@example.com';
//     const tPhone = '01000000000';

//     test(
//       'should return SuccessResponse when forgot password succeeds',
//       () async {
//         // Arrange
//         final response = ForgetPasswordResponseDto(
//           success: true,
//           statusCode: 200,
//           message: 'Operation completed successfully.',
//         );

//         when(mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone))
//             .thenAnswer((_) async => response);

//         // Act
//         final result = await repository.forgotPassword(
//           email: tEmail,
//           phone: tPhone,
//         );

//         // Assert
//         expect(result, isA<SuccessResponse<void>>());

//         verify(
//           mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone),
//         ).called(1);
//       },
//     );

//     test('should pass null phone when phone is not provided', () async {
//       // Arrange
//       final response = ForgetPasswordResponseDto(
//         success: true,
//         statusCode: 200,
//         message: 'Operation completed successfully.',
//       );

//       when(mockRemoteDataSource.forgotPassword(email: tEmail, phone: null))
//           .thenAnswer((_) async => response);

//       // Act
//       final result = await repository.forgotPassword(email: tEmail);

//       // Assert
//       expect(result, isA<SuccessResponse<void>>());

//       verify(mockRemoteDataSource.forgotPassword(email: tEmail, phone: null))
//           .called(1);
//     });

//     test('should return ErrorResponse when forgot password fails', () async {
//       // Arrange
//       final response = ForgetPasswordResponseDto(
//         success: false,
//         statusCode: 400,
//         message: 'Email is not registered',
//       );

//       when(mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone))
//           .thenAnswer((_) async => response);

//       // Act
//       final result = await repository.forgotPassword(
//         email: tEmail,
//         phone: tPhone,
//       );

//       // Assert
//       expect(result, isA<ErrorResponse>());

//       verify(mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone))
//           .called(1);
//     });

//     test(
//       'should return ErrorResponse when forgot password API throws exception',
//       () async {
//         // Arrange
//         when(mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone))
//             .thenThrow(Exception('Server error'));

//         // Act
//         final result = await repository.forgotPassword(
//           email: tEmail,
//           phone: tPhone,
//         );

//         // Assert
//         expect(result, isA<ErrorResponse>());

//         verify(
//           mockRemoteDataSource.forgotPassword(email: tEmail, phone: tPhone),
//         ).called(1);
//       },
//     );
//   });

//   // ============================================================
//   // RESET PASSWORD
//   // ============================================================

//   group('resetPassword', () {
//     const tEmail = 'test@example.com';
//     const tPhone = '01000000000';
//     const tOtp = '123456';
//     const tNewPassword = 'NewPassword@123';

//     test(
//       'should return SuccessResponse when reset password succeeds',
//       () async {
//         // Arrange
//         final response = MockResetPasswordResponseDto();

//         when(response.success).thenReturn(true);

//         when(
//           mockRemoteDataSource.resetPassword(
//             email: tEmail,
//             phone: tPhone,
//             otp: tOtp,
//             newPassword: tNewPassword,
//           ),
//         ).thenAnswer((_) async => response);

//         // Act
//         final result = await repository.resetPassword(
//           email: tEmail,
//           phone: tPhone,
//           otp: tOtp,
//           newPassword: tNewPassword,
//         );

//         // Assert
//         expect(result, isA<SuccessResponse<void>>());

//         verify(
//           mockRemoteDataSource.resetPassword(
//             email: tEmail,
//             phone: tPhone,
//             otp: tOtp,
//             newPassword: tNewPassword,
//           ),
//         ).called(1);
//       },
//     );

//     test('should return ErrorResponse when reset password fails', () async {
//       // Arrange
//       final response = MockResetPasswordResponseDto();

//       when(response.success).thenReturn(false);
//       when(response.message).thenReturn('Invalid OTP');

//       when(
//         mockRemoteDataSource.resetPassword(
//           email: tEmail,
//           phone: tPhone,
//           otp: tOtp,
//           newPassword: tNewPassword,
//         ),
//       ).thenAnswer((_) async => response);

//       // Act
//       final result = await repository.resetPassword(
//         email: tEmail,
//         phone: tPhone,
//         otp: tOtp,
//         newPassword: tNewPassword,
//       );

//       // Assert
//       expect(result, isA<ErrorResponse>());

//       verify(
//         mockRemoteDataSource.resetPassword(
//           email: tEmail,
//           phone: tPhone,
//           otp: tOtp,
//           newPassword: tNewPassword,
//         ),
//       ).called(1);
//     });

//     test(
//       'should return ErrorResponse when reset password API throws exception',
//       () async {
//         // Arrange
//         when(
//           mockRemoteDataSource.resetPassword(
//             email: tEmail,
//             phone: tPhone,
//             otp: tOtp,
//             newPassword: tNewPassword,
//           ),
//         ).thenThrow(Exception('Server error'));

//         // Act
//         final result = await repository.resetPassword(
//           email: tEmail,
//           phone: tPhone,
//           otp: tOtp,
//           newPassword: tNewPassword,
//         );

//         // Assert
//         expect(result, isA<ErrorResponse>());

//         verify(
//           mockRemoteDataSource.resetPassword(
//             email: tEmail,
//             phone: tPhone,
//             otp: tOtp,
//             newPassword: tNewPassword,
//           ),
//         ).called(1);
//       },
//     );
//   });
// }
