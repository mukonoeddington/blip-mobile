import 'package:cloud_functions/cloud_functions.dart';

class FunctionRequest {
  const FunctionRequest({
    required this.spaceId,
    required this.payload,
    this.createdVia = 'mobile_app',
  });

  final String spaceId;
  final String createdVia;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() {
    return {'spaceId': spaceId, 'createdVia': createdVia, 'payload': payload};
  }
}

class FunctionsService {
  FunctionsService({FirebaseFunctions? functions})
    : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<Map<String, Object?>> createMoneyEvent(FunctionRequest request) {
    return _call('createMoneyEvent', request);
  }

  Future<Map<String, Object?>> createDebtPayment(FunctionRequest request) {
    return _call('createDebtPayment', request);
  }

  Future<Map<String, Object?>> executeShortcut(FunctionRequest request) {
    return _call('executeShortcut', request);
  }

  Future<Map<String, Object?>> undoLastAction(FunctionRequest request) {
    return _call('undoLastAction', request);
  }

  Future<Map<String, Object?>> generateReport(FunctionRequest request) {
    return _call('generateReport', request);
  }

  Future<Map<String, Object?>> _call(
    String name,
    FunctionRequest request,
  ) async {
    final result = await _functions
        .httpsCallable(name)
        .call<Object?>(request.toJson());
    return Map<String, Object?>.from((result.data as Map?) ?? const {});
  }
}
