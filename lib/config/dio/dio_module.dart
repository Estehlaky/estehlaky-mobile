import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:estehlaky/config/dio/auth_interceptor.dart';
import 'package:estehlaky/core/constant/app_constants.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:injectable/injectable.dart';

@module
abstract class DioModule {
  @Named(AppConstants.refreshDioName)
  @lazySingleton
  Dio refreshDio(CookieJar cookieJar) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          AppConstants.requestWithX: AppConstants.httprequestxml,
          AppConstants.contentTypeHeaderKey: AppConstants.applicationJson,
        },
      ),
    );

    dio.interceptors.add(CookieManager(cookieJar));

    return dio;
  }

  @lazySingleton
  Dio dio(AuthInterceptor authInterceptor, CookieJar cookieJar) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          AppConstants.requestWithX: AppConstants.httprequestxml,
          AppConstants.contentTypeHeaderKey: AppConstants.applicationJson,
        },
      ),
    );

    authInterceptor.setMainDio(dio);

    // CookieManager comes after AuthInterceptor.
    // This makes it process response cookies before AuthInterceptor.
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(CookieManager(cookieJar));

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );

    return dio;
  }
}
