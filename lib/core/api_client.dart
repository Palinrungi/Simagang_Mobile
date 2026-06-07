import 'package:dio/dio.dart';
import 'storage.dart';
import 'constants.dart';

class ApiClient {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl:        ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers:        {'Accept': 'application/json'},
  ));

  static bool _initialized = false;

  static void init() {
    if (_initialized) return;
    _initialized = true;

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await AppStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401) {
          await AppStorage.clearAll();
          // TODO: dispatch event or use GlobalKey to navigate to login
        }
        handler.next(error);
      },
    ));
  }

  static Dio get instance {
    if (!_initialized) init();
    return _dio;
  }
}
