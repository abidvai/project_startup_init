import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:project_startup/utils/network/api_response.dart';

mixin ConnectivityMixin {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isConnected async {
    var result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<ApiResponse<Never>> noInternetResponse() async {
    return ApiResponse.error(
      message: "No Internet. Please Check your Internet Status",
      statusCode: -1,
    );
  }
}
