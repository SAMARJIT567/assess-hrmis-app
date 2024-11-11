import 'package:flutter/material.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LeaveController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.success;
  List<Leave> _leaves = [];
  List<LeaveType> _leaveTypes = [];
  List<LeaveAvailability> _leaveAvailability = [];

  ApiCallStatus get apiStatus => _apiStatus;
  List<Leave> get leaves => _leaves;
  List<LeaveType> get leaveTypes => _leaveTypes;
  List<LeaveAvailability> get leaveAvailability => _leaveAvailability;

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
