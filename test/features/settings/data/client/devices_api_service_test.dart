import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:estehlaky/features/settings/data/client/devices_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  late RequestOptions requestOptions;
  ResponseBody? responseBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;

    return responseBody ??
        ResponseBody.fromString(
          jsonEncode({
            'data': [],
            'success': true,
            'statusCode': 200,
            'message': 'Success',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late DevicesApiService apiService;

  setUp(() {
    adapter = FakeHttpClientAdapter();

    dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.com',
        headers: {Headers.contentTypeHeader: 'application/json'},
      ),
    );

    dio.httpClientAdapter = adapter;
    apiService = DevicesApiService(dio);
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('DevicesApiService', () {
    group('getSessions', () {
      test('should send GET request and return sessions response', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'data': [
              {
                'id': 'session-123',
                'deviceId': null,
                'ipAddress': '197.38.68.239',
                'userAgent': 'PostmanRuntime/2.21.0',
                'startedAt': '2026-12-19T10:00:00Z',
                'lastActiveAt': '2026-12-19T12:00:00Z',
                'expiresAt': '2026-12-20T10:00:00Z',
              },
            ],
            'success': true,
            'statusCode': 200,
            'message': 'Sessions retrieved successfully',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        final result = await apiService.getSessions();

        expect(adapter.requestOptions.method, 'GET');
        expect(adapter.requestOptions.path, contains(Endpoints.getSessions));

        expect(result, isA<SessionsResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Sessions retrieved successfully');

        expect(result.data, hasLength(1));
        expect(result.data.first.id, 'session-123');
        expect(result.data.first.deviceId, isNull);
        expect(result.data.first.userAgent, 'PostmanRuntime/2.21.0');
      });

      test(
        'should return empty sessions list when no sessions exist',
        () async {
          adapter.responseBody = ResponseBody.fromString(
            jsonEncode({
              'data': [],
              'success': true,
              'statusCode': 200,
              'message': 'No sessions found',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );

          final result = await apiService.getSessions();

          expect(result.data, isEmpty);
          expect(result.success, true);
        },
      );
    });

    group('deleteSession', () {
      test('should send DELETE request with session ID', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Session deleted successfully',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        const sessionId = 'session-123';

        final result = await apiService.deleteSession(sessionId);

        expect(adapter.requestOptions.method, 'DELETE');
        expect(
          adapter.requestOptions.path,
          contains(Endpoints.deleteSession.replaceAll('{id}', sessionId)),
        );

        expect(result, isA<SessionActionModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Session deleted successfully');
      });
    });

    group('Error handling', () {
      test('should throw DioException when server returns 400', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 400,
            'message': 'Invalid request',
          }),
          400,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(() => apiService.getSessions(), throwsA(isA<DioException>()));
      });

      test('should throw DioException when server returns 401', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 401,
            'message': 'Unauthorized',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(() => apiService.getSessions(), throwsA(isA<DioException>()));
      });

      test('should throw DioException when server returns 500', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 500,
            'message': 'Internal server error',
          }),
          500,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(
          () => apiService.deleteSession('session-123'),
          throwsA(isA<DioException>()),
        );
      });
    });
  });
}
