import 'package:estehlaky/features/settings/data/data_sources/impl/remote/devices_remote_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/features/settings/data/client/devices_api_service.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';

import 'devices_remote_data_source_impl_test.mocks.dart';

@GenerateMocks([DevicesApiService])
void main() {
  late MockDevicesApiService mockApiService;
  late DevicesRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiService = MockDevicesApiService();
    dataSource = DevicesRemoteDataSourceImpl(mockApiService);
  });

  group('DevicesRemoteDataSourceImpl', () {
    group('getSessions', () {
      final sessionsResponse = SessionsResponseModel(
        data: [],
        success: true,
        statusCode: 200,
        message: 'Sessions retrieved successfully',
      );

      test('should call apiService.getSessions and return response', () async {
        when(mockApiService.getSessions())
            .thenAnswer((_) async => sessionsResponse);

        final result = await dataSource.getSessions();

        expect(result, sessionsResponse);

        verify(mockApiService.getSessions()).called(1);
        verifyNoMoreInteractions(mockApiService);
      });

      test('should propagate exception from apiService', () async {
        when(mockApiService.getSessions()).thenThrow(Exception('Server error'));

        expect(() => dataSource.getSessions(), throwsA(isA<Exception>()));

        verify(mockApiService.getSessions()).called(1);
      });
    });

    group('deleteSession', () {
      const sessionId = 'session-123';

      const actionResponse = SessionActionModel(
        success: true,
        statusCode: 200,
        message: 'Session deleted successfully',
      );

      test('should call apiService.deleteSession with correct ID', () async {
        when(mockApiService.deleteSession(sessionId))
            .thenAnswer((_) async => actionResponse);

        final result = await dataSource.deleteSession(sessionId);

        expect(result, actionResponse);

        verify(mockApiService.deleteSession(sessionId)).called(1);
        verifyNoMoreInteractions(mockApiService);
      });

      test('should propagate exception from apiService', () async {
        when(mockApiService.deleteSession(sessionId))
            .thenThrow(Exception('Delete failed'));

        expect(
          () => dataSource.deleteSession(sessionId),
          throwsA(isA<Exception>()),
        );

        verify(mockApiService.deleteSession(sessionId)).called(1);
      });
    });
  });
}
