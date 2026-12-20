import 'package:cookie_jar/cookie_jar.dart';
import 'package:injectable/injectable.dart';

@module
abstract class CookieJarModule {
  @lazySingleton
  CookieJar get cookieJar => CookieJar();
}
