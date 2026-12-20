import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/data/data_sources/contract/remote/devices_remote_data_source.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';
import 'package:estehlaky/features/settings/data/repositories/devices_repository_impl.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';

import 'devices_repository_impl_test.mocks.dart';

@GenerateMocks([DevicesRemoteDataSource])
void main() {
  late MockDevicesRemoteDataSource mockRemoteDataSource;
  late DevicesRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockDevicesRemoteDataSource();
    repository = DevicesRepositoryImpl(mockRemoteDataSource);
  });

  group('DevicesRepositoryImpl', () {
    group('getSessions', () {
      test('should return SuccessResponse when request succeeds', () async {
        final response = SessionsResponseModel(
          data: [],
          success: true,
          statusCode: 200,
          message: 'Sessions retrieved successfully',
        );

        when(mockRemoteDataSource.getSessions())
            .thenAnswer((_) async => response);

        final result = await repository.getSessions();

        expect(result, isA<SuccessResponse<SessionsResponseEntity>>());

        verify(mockRemoteDataSource.getSessions()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should return ErrorResponse when success is false', () async {
        final response = SessionsResponseModel(
          data: [],
          success: false,
          statusCode: 400,
          message: 'Failed to retrieve sessions',
        );

        when(mockRemoteDataSource.getSessions())
            .thenAnswer((_) async => response);

        final result = await repository.getSessions();

        expect(result, isA<ErrorResponse<SessionsResponseEntity>>());

        verify(mockRemoteDataSource.getSessions()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.getSessions())
            .thenThrow(Exception('Server error'));

        final result = await repository.getSessions();

        expect(result, isA<ErrorResponse<SessionsResponseEntity>>());

        verify(mockRemoteDataSource.getSessions()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });

    group('deleteSession', () {
      const sessionId = 'session-123';

      test('should return SuccessResponse when deletion succeeds', () async {
        const response = SessionActionModel(
          success: true,
          statusCode: 200,
          message: 'Session deleted successfully',
        );

        when(mockRemoteDataSource.deleteSession(sessionId))
            .thenAnswer((_) async => response);

        final result = await repository.deleteSession(sessionId);

        expect(result, isA<SuccessResponse<SessionActionEntity>>());

        verify(mockRemoteDataSource.deleteSession(sessionId)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should return ErrorResponse when deletion fails', () async {
        const response = SessionActionModel(
          success: false,
          statusCode: 400,
          message: 'Failed to delete session',
        );

        when(mockRemoteDataSource.deleteSession(sessionId))
            .thenAnswer((_) async => response);

        final result = await repository.deleteSession(sessionId);

        expect(result, isA<ErrorResponse<SessionActionEntity>>());

        verify(mockRemoteDataSource.deleteSession(sessionId)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.deleteSession(sessionId))
            .thenThrow(Exception('Delete failed'));

        final result = await repository.deleteSession(sessionId);

        expect(result, isA<ErrorResponse<SessionActionEntity>>());

        verify(mockRemoteDataSource.deleteSession(sessionId)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });
  });
}
