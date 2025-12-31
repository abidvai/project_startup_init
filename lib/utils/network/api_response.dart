class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;
  final dynamic error;

  ApiResponse.success({required this.data, this.message, this.statusCode})
    : success = true,
      error = false;

  ApiResponse.error({this.message, this.statusCode, this.error, this.data})
    : success = false;

  @override
  String toString() {
    return 'APiResponse(success: $success, data: $data, message: $message, statusCode: $statusCode)';
  }
}
