import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/services/services.dart';

class PayslipController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.success;

  ApiCallStatus get apiStatus => _apiStatus;

  Map<String, dynamic>? _salary;
  Map<String, dynamic>? _salaryBlock;
  Map<String, dynamic>? _empDetails;

  List<dynamic> _claims = [];
  List<dynamic> _deductions = [];

  Map<String, dynamic>? get salary => _salary;
  Map<String, dynamic>? get salaryBlock => _salaryBlock;
  Map<String, dynamic>? get empDetails => _empDetails;

  List<dynamic> get claims => _claims;
  List<dynamic> get deductions => _deductions;

  Future<void> fetchPayslip(int month, int year) async {
  _apiStatus = ApiCallStatus.loading;
  notifyListeners();

  try {
    final url =
        '${dotenv.env['FINANCE_APP']}${dotenv.env['PAYSLIP']}?month=$month&year=$year';

    debugPrint('PAYSLIP API URL: $url');

    final response = await ApiBaseHelper.get(url);

    debugPrint('PAYSLIP STATUS CODE: ${response.statusCode}');
    debugPrint('PAYSLIP RESPONSE DATA: ${response.data}');

    if (response.statusCode == 200) {
      final data = response.data;

      debugPrint('PAYSLIP STATUS: ${data['status_code']}');
      debugPrint('SALARY: ${data['salary']}');
      debugPrint('SALARY BLOCK: ${data['salary_block']}');
      debugPrint('EMP DETAILS: ${data['emp_details']}');
      debugPrint('CLAIMS: ${data['claims']}');
      debugPrint('DEDUCTIONS: ${data['deductions']}');

      // if (data['status_code'] == 1) {
      //   // _salary = data['salary'];
      //   // _salaryBlock = data['salary_block'];
      //   // _empDetails = data['emp_details'];

      //   // _claims = data['claims'] ?? [];
      //   // _deductions = data['deductions'] ?? [];

      //   // _apiStatus = ApiCallStatus.success;
      // } 
      if (data['status_code'] == 1) {

        // ---------------------------------------------------------
        // Salary
        // ---------------------------------------------------------
        _salary = Map<String, dynamic>.from(
          data['salary'] ?? {},
        );

        // ---------------------------------------------------------
        // IMPORTANT:
        // designation and department are returned by API
        // outside the salary object.
        //
        // Add them into _salary so payslip_screen.dart can access:
        // salary['designation']
        // salary['department']
        // ---------------------------------------------------------
        _salary!['designation'] =
            data['designation']?.toString() ?? '';

        _salary!['department'] =
            data['department']?.toString() ?? '';

        _salary!['designation_id'] =
            data['designation_id'];

        _salary!['department_id'] =
            data['department_id'];

        // ---------------------------------------------------------
        // Other payslip data
        // ---------------------------------------------------------
        _salaryBlock = data['salary_block'];
        _empDetails = data['emp_details'];

        _claims = data['claims'] ?? [];
        _deductions = data['deductions'] ?? [];

        _apiStatus = ApiCallStatus.success;
      } else {
        _clearPayslip();
        _apiStatus = ApiCallStatus.empty;
      }
    } else {
      _clearPayslip();
      _apiStatus = ApiCallStatus.error;
    }
  } on DioException catch (error) {
    debugPrint('PAYSLIP API ERROR: ${error.message}');
    debugPrint('PAYSLIP ERROR RESPONSE: ${error.response?.data}');

    _clearPayslip();

    if (error.type == DioExceptionType.connectionError) {
      _apiStatus = ApiCallStatus.networkError;
    } else {
      _apiStatus = ApiCallStatus.error;
    }
  } catch (e) {
    debugPrint('PAYSLIP ERROR: $e');

    _clearPayslip();
    _apiStatus = ApiCallStatus.error;
  }

  notifyListeners();
}

  void _clearPayslip() {
    _salary = null;
    _salaryBlock = null;
    _empDetails = null;
    _claims = [];
    _deductions = [];
  }
}