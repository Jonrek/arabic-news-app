import 'dart:async';
import 'dart:convert';

import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:http/http.dart' as http;

/// عميل جلب بسيط وآمن: timeout صريح، قبول JSON، وتحويل الخطأ إلى
/// [ApiException] مصنّفة قبل وصولها إلى الواجهة.
class HttpClientService {
  HttpClientService({
    http.Client? client,
    this.timeout = ApiEndpoints.defaultTimeout,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// يجلب مستند JSON ويعيد الخريطة، أو يرمي [ApiException].
  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    String? ifNoneMatch,
    void Function(String etag)? onEtag,
  }) async {
    final headers = <String, String>{
      'accept': 'application/json, text/plain;q=0.9',
      if (ifNoneMatch != null && ifNoneMatch.isNotEmpty)
        'if-none-match': ifNoneMatch,
    };

    late final http.Response response;
    try {
      response = await _client.get(uri, headers: headers).timeout(timeout);
    } on http.ClientException catch (error) {
      throw ApiException(
        ApiErrorKind.network,
        'فشل طلب الشبكة: ${error.message}',
        endpoint: uri.path,
        cause: error,
      );
    } on TimeoutException catch (error) {
      throw ApiException(
        ApiErrorKind.timeout,
        'انتهت مهلة الطلب',
        endpoint: uri.path,
        cause: error,
      );
    } catch (error) {
      throw ApiException(
        ApiErrorKind.network,
        'خطأ غير متوقع في الشبكة',
        endpoint: uri.path,
        cause: error,
      );
    }

    // 304 يعني أن النسخة المحلية ما زالت صالحة.
    if (response.statusCode == 304) {
      throw const ApiException(
        ApiErrorKind.invalidPayload,
        'not modified',
        statusCode: 304,
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        ApiErrorKind.httpStatus,
        'HTTP ${response.statusCode}',
        statusCode: response.statusCode,
        endpoint: uri.path,
      );
    }

    final etag = response.headers['etag'];
    if (etag != null && etag.isNotEmpty) onEtag?.call(etag);

    try {
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          ApiErrorKind.invalidPayload,
          'الجذر ليس كائن JSON',
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException(
        ApiErrorKind.invalidJson,
        'تعذّر تحليل JSON',
        endpoint: uri.path,
        cause: error,
      );
    }
  }

  /// جلب نص/XML للتحقق من مصادر RSS المحلية.
  Future<String> getText(Uri uri) async {
    try {
      final response = await _client.get(uri, headers: <String, String>{
        'accept': 'application/rss+xml, application/xml, text/xml, */*',
      }).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          ApiErrorKind.httpStatus,
          'HTTP ${response.statusCode}',
          statusCode: response.statusCode,
          endpoint: uri.path,
        );
      }
      return utf8.decode(response.bodyBytes, allowMalformed: true);
    } on ApiException {
      rethrow;
    } on TimeoutException catch (error) {
      throw ApiException(
        ApiErrorKind.timeout,
        'انتهت مهلة الطلب',
        endpoint: uri.path,
        cause: error,
      );
    } catch (error) {
      throw ApiException(
        ApiErrorKind.network,
        'فشل طلب الشبكة',
        endpoint: uri.path,
        cause: error,
      );
    }
  }

  void dispose() => _client.close();
}
