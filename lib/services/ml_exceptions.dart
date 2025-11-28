// Custom exceptions for ML service
class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  
  @override
  String toString() => 'Network Error: $message';
}

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
  
  @override
  String toString() => 'Server Error: $message';
}

class AnalysisException implements Exception {
  final String message;
  AnalysisException(this.message);
  
  @override
  String toString() => 'Analysis Error: $message';
}

class ModelException implements Exception {
  final String message;
  ModelException(this.message);
  
  @override
  String toString() => 'Model Error: $message';
}
