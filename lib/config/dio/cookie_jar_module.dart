import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:injectable/injectable.dart';

@module
abstract class CookieJarModule {
  @preResolve
  @lazySingleton
  Future<CookieJar> get cookieJar async {
    final directory = await getApplicationDocumentsDirectory();

    final cookiePath = '${directory.path}/cookies/';

    return PersistCookieJar(
      storage: FileStorage(cookiePath),
      persistSession: true,
    );
  }
}
