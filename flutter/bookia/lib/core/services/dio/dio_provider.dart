import 'package:bookia/core/services/dio/apis.dart';
import 'package:bookia/core/services/dio/base_response.dart';
import 'package:bookia/core/services/dio/failure.dart';
import 'package:chili_debug_view/chili_debug_view.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class DioProvider {
  static late Dio dio;

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: Apis.baseUrl,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      ),
    );
    dio.interceptors.add(NetworkLoggerInterceptor());
  }

  static Future<Either<Failure, dynamic>> post({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) async {
    // get response
    // check if success (return right body)
    // check if failure (return left body/message)

    try {
      var response = await dio.post(
        endpoint,
        data: data,
        options: Options(headers: headers),
        queryParameters: params,
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } on Exception catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  static Either<Failure, dynamic> _handleResponse(Response<dynamic> response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      var json = response.data as Map<String, dynamic>;
      if (json.containsKey("data")) {
        try {
          var base = BaseResponse.fromJson(json);
          return Right(base.data);
        } on Exception catch (e) {
          return Left(ParsingFailure(message: e.toString()));
        }
      } else {
        return Right(json);
      }
    } else {
      return Left(ServerFailure(message: response.data['message']));
    }
  }

  static Failure _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.badResponse:
        return e.response?.data['message'] == null
            ? ServerFailure(message: e.message ?? "")
            : ServerFailure(message: e.response?.data['message']);
      default:
        return ServerFailure(message: e.message ?? "");
    }
  }

  static Future<Response> postApi({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) {
    return dio.post(
      endpoint,
      data: data,
      options: Options(headers: headers),
      queryParameters: params,
    );
  }

  static Future<Response> getApi({
    required String endpoint,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) {
    return dio.get(
      endpoint,
      options: Options(headers: headers),
      queryParameters: params,
    );
  }

  static Future<Response> putApi({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) {
    return dio.put(
      endpoint,
      data: data,
      options: Options(headers: headers),
      queryParameters: params,
    );
  }

  static Future<Response> deleteApi({
    required String endpoint,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) {
    return dio.delete(
      endpoint,
      options: Options(headers: headers),
      queryParameters: params,
    );
  }

  static Future<Response> patchApi({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? params,
  }) {
    return dio.patch(
      endpoint,
      data: data,
      options: Options(headers: headers),
      queryParameters: params,
    );
  }
}
