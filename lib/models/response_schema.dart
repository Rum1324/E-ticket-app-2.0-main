class ValidationResponseSchema {
  ValidationResponseSchema(
      {required this.code,
      required this.timestamp,
      required this.msg});

  final int code;
  final String timestamp;
  final String msg;
}
