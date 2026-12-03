import 'package:dio/dio.dart';
import 'storage_service.dart';
import 'package:flutter/foundation.dart';

// ── App Config ─────────────────────────────────────────────────────────────
const String _kBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://studyapp-e1sp.onrender.com/api/v1',
);

// Paths that call Groq AI and can take 60-90 seconds
const _kLongTimeoutPaths = ['/tests/create', '/analyse', '/exam-plan/create'];

// Public auth routes where 401 means wrong credentials/token, never trigger session logout
const _kPublicAuthPaths = [
  '/auth/login',
  '/auth/signup',
  '/auth/refresh',
  '/auth/forgot-password',
  '/auth/reset-password',
];

class DioClient {
  static Dio? _instance;
  static VoidCallback? onUnauthorized;
  static Future<void>? _warmUpFuture;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static String get _healthUrl {
    final uri = Uri.parse(_kBaseUrl);
    return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}/health';
  }

  /// Pre-warms the backend (e.g. Render free-tier cold start) in the background
  /// so login/signup responds quickly when the user taps Submit.
  static Future<void> warmUpServer() {
    _warmUpFuture ??= _doWarmUp();
    return _warmUpFuture!;
  }

  static Future<void> _doWarmUp() async {
    try {
      await Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      )).get(_healthUrl);
    } catch (_) {
      // Allow subsequent attempts if initial ping failed
      _warmUpFuture = null;
    }
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: _kBaseUrl,
      connectTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 90), // default; overridden per-request below
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(_TimeoutInterceptor());
    dio.interceptors.add(_AuthInterceptor(dio));
    dio.interceptors.add(_ColdStartRetryInterceptor(dio));

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
          requestHeader: false,
          responseHeader: false,
        ),
      );
    }

    return dio;
  }
}

/// Retries once on transient 502/503/504 gateway errors (Render cold-start wakeup).
class _ColdStartRetryInterceptor extends Interceptor {
  final Dio _dio;
  _ColdStartRetryInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;
    final isSafeRetry = err.requestOptions.method == 'GET' ||
        err.requestOptions.path.contains('/auth/login') ||
        err.requestOptions.path.contains('/auth/signup');

    if (!alreadyRetried &&
        isSafeRetry &&
        (status == 502 || status == 503 || status == 504)) {
      err.requestOptions.extra['_retried'] = true;
      try {
        await Future.delayed(const Duration(seconds: 2));
        final response = await _dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        if (e is DioException) {
          return handler.next(e);
        }
      }
    }
    handler.next(err);
  }
}

/// Per-request timeout — give AI-heavy routes 3 minutes.
class _TimeoutInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isLong = _kLongTimeoutPaths.any((p) => options.path.contains(p));
    if (isLong) {
      options.receiveTimeout = const Duration(minutes: 3);
      options.connectTimeout = const Duration(seconds: 60);
    }
    handler.next(options);
  }
}

class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  Future<bool>? _refreshFuture;

  _AuthInterceptor(this._dio);

  bool _isPublicAuth(String path) =>
      _kPublicAuthPaths.any((p) => path.contains(p));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!_isPublicAuth(options.path)) {
      final token = await StorageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isPublicAuth(err.requestOptions.path)) {
      // If a refresh is already in progress, wait for it
      if (_refreshFuture != null) {
        try {
          final refreshed = await _refreshFuture!;
          if (refreshed) {
            final token = await StorageService.getAccessToken();
            err.requestOptions.headers['Authorization'] = 'Bearer $token';
            final response = await _dio.fetch(err.requestOptions);
            return handler.resolve(response);
          }
        } catch (_) {}
      } else {
        // Start a new refresh process
        _refreshFuture = _refreshTokens();
        try {
          final refreshed = await _refreshFuture!;
          if (refreshed) {
            final token = await StorageService.getAccessToken();
            err.requestOptions.headers['Authorization'] = 'Bearer $token';
            final response = await _dio.fetch(err.requestOptions);
            return handler.resolve(response);
          } else {
            await StorageService.clearSession();
            DioClient.onUnauthorized?.call();
          }
        } on DioException catch (e) {
          // If the refresh request itself got a 401/403, we clear tokens.
          if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
            await StorageService.clearSession();
            DioClient.onUnauthorized?.call();
          }
          // Otherwise, it was a network error (like Render waking up timeout). Let the error bubble up without logging out.
        } catch (_) {
          // Non-dio error, just let it fail without clearing tokens.
        } finally {
          _refreshFuture = null;
        }
      }
    }
    handler.next(err);
  }

  Future<bool> _refreshTokens() async {
    final refreshToken = await StorageService.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await Dio(BaseOptions(baseUrl: _kBaseUrl, connectTimeout: const Duration(seconds: 30), receiveTimeout: const Duration(seconds: 30)))
          .post('/auth/refresh', data: {'refreshToken': refreshToken});

      final data = response.data['data'];
      await StorageService.saveTokens(data['accessToken'], data['refreshToken']);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        return false;
      }
      rethrow;
    }
  }
}

// ── API Response Helper ─────────────────────────────────────────────────────
extension ApiResponse on Response {
  dynamic get apiData => data['data'];
}
