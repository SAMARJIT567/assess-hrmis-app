import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';

class LeaveController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.success;
  List<Leave> _leaves = [];
  List<LeaveType> _leaveTypes = [];
  List<LeaveAvailability> _leaveAvailability = [];
  final bool _canTakeHalfLeave = false;  // default
  bool get canTakeHalfLeave => _canTakeHalfLeave;


  ApiCallStatus get apiStatus => _apiStatus;
  List<Leave> get leaves => _leaves;
  List<LeaveType> get leaveTypes => _leaveTypes;
  List<LeaveAvailability> get leaveAvailability => _leaveAvailability;

  /// Fetches all leave applications of the logged in user, leave types and
  /// leave availability.
  ///
  /// This function first sets the [ApiCallStatus] to [ApiCallStatus.loading],
  /// then sends a GET request to the leave API. The response is then parsed and
  /// the leave applications, leave types and leave availability are updated. The
  /// [ApiCallStatus] is then set to [ApiCallStatus.success] if the request is
  /// successful, or [ApiCallStatus.error] if the request fails.
  ///
  /// The [LeaveController] notifies its listeners after the request is
  /// completed.
  Future<void> fetchLeaves() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['LEAVES']}',
      );

      if (response.statusCode == 200) {
        final List<dynamic> leaveData = response.data['my_applications'];
        _leaves = leaveData.map((json) => Leave.fromJson(json)).toList();

        final List<dynamic> leaveTypeData = response.data['leave_type'];
        _leaveTypes =
            leaveTypeData.map((json) => LeaveType.fromJson(json)).toList();

        final List<dynamic> availabilityData =
            response.data['leave_availability'];
        _leaveAvailability = availabilityData
            .map((json) => LeaveAvailability.fromJson(json))
            .toList();

        _apiStatus = ApiCallStatus.success;
      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } on DioException catch (error) {
      _handleDioError(error);
    }
    notifyListeners();
  }

  /// Submits a leave request to the server.
  ///
  /// This function sends a POST request with the given parameters to the leave
  /// API. The response is then parsed and the result is returned. The
  /// [ApiCallStatus] is also updated accordingly.
  ///
  /// The parameters are:
  ///
  /// - [leaveTypeId]: The ID of the leave type.
  /// - [startDate]: The start date of the leave period.
  /// - [endDate]: The end date of the leave period.
  /// - [isHalfDay]: A boolean indicating whether the leave is half a day.
  /// - [halfDayDate]: The date of the half day leave, if applicable.
  /// - [reason]: The reason for the leave.
  /// - [attachmentPath]: The path of the attachment, if any.
  ///
  /// The function returns a [LeaveResult] which contains the result of the
  /// request. If the request is successful, the [LeaveResult] will contain a
  /// success message. If the request fails, the [LeaveResult] will contain an
  /// error message.
  Future<LeaveResult> requestLeave({
    required String leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    required String isHalfDay,
    DateTime? halfDayDate,
    required String reason,
    String? attachmentPath,
  }) async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final empId = await SessionManagerServcie().getUserId();

      if (empId == null) {
        return LeaveResult.error('User session not found');
      }

      final formData = FormData.fromMap({
        'leave_type': leaveTypeId,
        'form_date': startDate.toIso8601String().split('T')[0],
        'to_date': endDate.toIso8601String().split('T')[0],
        'is_half_day': isHalfDay,
        'apply_for': 'self',
        'employee_id': empId,
        if (halfDayDate != null)
          'half_day': halfDayDate.toIso8601String().split('T')[0],
        'reason': reason,
      });

      if (attachmentPath != null) {
        formData.files.add(
          MapEntry(
            'attachment',
            await MultipartFile.fromFile(attachmentPath),
          ),
        );
      }

      final response = await ApiBaseHelper.postMultipart(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['REQUEST_LEAVE']}',
        formData,
      );

      if (response.statusCode == 200) {
        await fetchLeaves(); // Refresh the leaves list
        return LeaveResult.success('Leave request submitted successfully');
      } else {
        _apiStatus = ApiCallStatus.error;
        return LeaveResult.error('Failed to submit leave request');
      }
    } on DioException catch (error) {
      return _handleDioError(error);
    }
  }

  /// Submits a leave withdrawal request to the server.
  ///
  /// This function sends a POST request with the given parameters to withdraw
  /// an approved leave. The response is parsed and the result is returned.
  /// The [ApiCallStatus] is also updated accordingly.
  ///
  /// The parameters are:
  ///
  /// - [appId]: The ID of the original leave application.
  /// - [fromDate]: The start date of the withdrawal period.
  /// - [toDate]: The end date of the withdrawal period.
  /// - [description]: The reason for withdrawing the leave.
  /// - [attachmentPath]: The path of the supporting document, if any.
  ///
  /// Returns a [LeaveResult] containing the result of the request.
  Future<LeaveResult> withdrawLeave({
    required String appId,
    required DateTime fromDate,
    required DateTime toDate,
    required String description,
    String? attachmentPath,
  }) async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final empId = await SessionManagerServcie().getUserId();

      if (empId == null) {
        return LeaveResult.error('User session not found');
      }

      final formData = FormData.fromMap({
        'app_id': appId,
        'withdraw_from_date': fromDate.toIso8601String().split('T')[0],
        'withdraw_to_date': toDate.toIso8601String().split('T')[0],
        'withdraw_description': description,
      });

      if (attachmentPath != null) {
        formData.files.add(
          MapEntry(
            'withdraw_document',
            await MultipartFile.fromFile(attachmentPath),
          ),
        );
      }

      final response = await ApiBaseHelper.postMultipart(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['WITHDRAW_LEAVE']}',
        formData,
      );

      if (response.statusCode == 200) {
        await fetchLeaves(); // Refresh the leaves list
        return LeaveResult.success(
            'Leave withdrawal request submitted successfully');
      } else {
        _apiStatus = ApiCallStatus.error;
        return LeaveResult.error('Failed to submit leave withdrawal request');
      }
    } on DioException catch (error) {
      return _handleDioError(error);
    }
  }

  /// Submits a leave extension request to the server.
  ///
  /// This function sends a POST request with the given parameters to extend
  /// an approved leave. The response is parsed and the result is returned.
  /// The [ApiCallStatus] is also updated accordingly.
  ///
  /// The parameters are:
  ///
  /// - [appId]: The ID of the original leave application.
  /// - [fromDate]: The start date of the extension period.
  /// - [toDate]: The end date of the extension period.
  /// - [description]: The reason for extending the leave.
  /// - [attachmentPath]: The path of the supporting document, if any.
  ///
  /// Returns a [LeaveResult] containing the result of the request.
  Future<LeaveResult> extendLeave({
    required String appId,
    required DateTime fromDate,
    required DateTime toDate,
    required String description,
    String? attachmentPath,
  }) async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final empId = await SessionManagerServcie().getUserId();

      if (empId == null) {
        return LeaveResult.error('User session not found');
      }

      final formData = FormData.fromMap({
        'ex_app_id': appId,
        'ex_from_date': fromDate.toIso8601String().split('T')[0],
        'ex_to_date': toDate.toIso8601String().split('T')[0],
        'ex_description': description,
      });

      if (attachmentPath != null) {
        formData.files.add(
          MapEntry(
            'extensn_document',
            await MultipartFile.fromFile(attachmentPath),
          ),
        );
      }

      final response = await ApiBaseHelper.postMultipart(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['EXTEND_LEAVE']}',
        formData,
      );

      if (response.statusCode == 200) {
        await fetchLeaves(); // Refresh the leaves list
        return LeaveResult.success(
            'Leave extension request submitted successfully');
      } else {
        _apiStatus = ApiCallStatus.error;
        return LeaveResult.error('Failed to submit leave extension request');
      }
    } on DioException catch (error) {
      return _handleDioError(error);
    }
  }

  /// Handles a DioException and sets the appropriate ApiCallStatus. If the
  /// error is a connection error, sets the ApiCallStatus to networkError. If
  /// the error is a badResponse, sets the ApiCallStatus to empty. Otherwise,
  /// sets the ApiCallStatus to error. Notifies the listeners and returns a
  /// LeaveResult with the appropriate error message.
  LeaveResult _handleDioError(DioException error) {
    String errorMessage = 'Failed to submit leave request';

    switch (error.type) {
      case DioExceptionType.connectionError:
        _apiStatus = ApiCallStatus.networkError;
        errorMessage = 'Network error occurred';
        break;
      case DioExceptionType.badResponse:
        _apiStatus = ApiCallStatus.empty;
        errorMessage = 'Invalid response from server';
        break;
      default:
        _apiStatus = ApiCallStatus.error;
    }

    notifyListeners();
    return LeaveResult.error(errorMessage);
  }
}

class LeaveResult {
  final bool success;
  final String message;

  LeaveResult.success(this.message) : success = true;
  LeaveResult.error(this.message) : success = false;
}
