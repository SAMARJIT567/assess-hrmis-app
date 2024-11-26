import 'package:flutter/foundation.dart';
import 'package:gmda_hr/models/master_data_model.dart';
import 'package:gmda_hr/services/master_data_service.dart';

class MasterDataProvider with ChangeNotifier {
  MasterDataModel? _masterData;
  bool _isLoading = false;
  String? _error;

  MasterDataModel? get masterData => _masterData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMasterData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _masterData = await MasterDataService.fetchMasterData();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper method to get department name by ID
  String? getDepartmentNameById(int departmentId) {
    if (_masterData == null) return null;
    
    try {
      return _masterData!.departments
          .firstWhere((dept) => dept.id == departmentId)
          .name;
    } catch (e) {
      return null;
    }
  }

  // Helper method to get designation name by ID
  String? getDesignationNameById(int designationId) {
    if (_masterData == null) return null;
    
    try {
      return _masterData!.designations
          .firstWhere((desig) => desig.id == designationId)
          .name;
    } catch (e) {
      return null;
    }
  }

  String? getDepartmentSectionNameById(int departmentSectionId) {
    if (_masterData == null) return null;
    
    try {
      return _masterData!.departmentSections
          .firstWhere((section) => section.id == departmentSectionId)
          .name;
    } catch (e) {
      return null;
    }
  }

}
