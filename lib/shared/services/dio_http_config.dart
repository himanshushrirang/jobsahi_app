import 'package:dio/dio.dart';

import 'dio_http_config_io.dart'
    if (dart.library.html) 'dio_http_config_stub.dart';

void configureDioHttpClient(Dio dio, String userAgent) {
  configureDioHttpClientImpl(dio, userAgent);
}
