import 'package:flutter/foundation.dart';
import 'package:gmda_hr/models/master_data_model.dart';
import 'package:gmda_hr/services/master_data_service.dart';

// Global singleton provider for master data
class GlobalMasterDataProvider extends ChangeNotifier {
  // Singleton instance
  static final GlobalMasterDataProvider _instance =
      GlobalMasterDataProvider._internal();
  static GlobalMasterDataProvider get instance => _instance;

  // Private constructor
  GlobalMasterDataProvider._internal() {
    // Fetch master data when the provider is first created
    fetchMasterData();
  }

  // Original MasterDataProvider implementation
  // final MasterDataService _masterDataService = MasterDataService();

  MasterDataModel? _masterData;
  bool _isLoading = false;
  String? _error;

  // Getters
  MasterDataModel? get masterData => _masterData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch master data method
  Future<void> fetchMasterData() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _masterData = await MasterDataService.fetchMasterData();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
    }

    notifyListeners();
  }

  // Existing helper methods from the original implementation
  String getDepartmentNameById(int departmentId) {
    return _masterData?.departments
            .firstWhere((dept) => dept.id == departmentId)
            .name ??
        'N/A';
  }

  String getDesignationNameById(int designationId) {
    try {
      return _masterData?.designations
              .firstWhere((desig) => desig.id == designationId)
              .name ??
          'N/A';
    } catch (e) {
      return 'N/A';
    }
  }

  String getDepartmentSectionNameById(int departmentSectionId) {
    try {
      return _masterData?.departmentSections
              .firstWhere((section) => section.id == departmentSectionId)
              .name ??
          'N/A';
    } catch (e) {
      return 'N/A';
    }
  }
}
