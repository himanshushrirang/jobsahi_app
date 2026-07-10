import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

void configureDioHttpClientImpl(Dio dio, String userAgent) {
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.userAgent = userAgent;
      return client;
    },
  );
}
