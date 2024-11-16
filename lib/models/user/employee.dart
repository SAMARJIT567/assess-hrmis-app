class Employee {
  final int id;
  final int userId;
  final String code;
  final String? title;
  final String firstName;
  final String? middleName;
  final String lastName;
  final int religionId;
  final int casteId;
  final String category;
  final String nationality;
  final String motherTongue;
  final DateTime dob;
  final String? placeOfBirth;
  final int maritalStatusId;
  final DateTime marriageDate;
  final String spouseName;
  final String bloodGroup;
  final String identificationMark;
  final String? identificationMark1;
  final String? eyesight;
  final double? height;
  final double? weight;
  final String mobileNumber;
  final String fathersName;
  final String mothersName;
  final String vehicleNo;
  final String profilePath;
  final String? presentAddress1;
  final String? presentAddress2;
  final String? presentAddressLandmark;
  final String? presentPs;
  final String? presentPo;
  final String presentCity;
  final String presentDistrict;
  final String presentState;
  final String presentPin;
  final String? permanentAddress1;
  final String? permanentAddress2;
  final String? permanentAddress3;
  final String? communicationAddress1;
  final String? communicationAddressLandmark;
  final String? communicationPs;
  final String? communicationPo;
  final String? communicationCity;
  final String? communicationDistrict;
  final String? communicationState;
  final String? communicationPin;
  final String? permanentAddressLandmark;
  final String? permanentPs;
  final String? permanentPo;
  final String permanentCity;
  final String permanentDistrict;
  final String permanentState;
  final String permanentPin;
  final String? homeTownCity;
  final String? homeTownDistrict;
  final String? homeTownState;
  final String? homeTownPin;
  final double? distanceToHome;
  final String? appointmentType;
  final int? designationId;
  final int? departmentId;
  final int? paybandId;
  final int? gradeId;
  final String? bankAcNo;
  final String? bankIfscNo;
  final String? pfNo;
  final String? esicNo;
  final String? passportNo;
  final String? panNo;
  final DateTime? datetimeOfJoining;
  final DateTime? dateOfRetirement;
  final DateTime? confirmDate;
  final String? incrementMonth;
  final String gender;
  final DateTime? createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Employee({
    required this.id,
    required this.userId,
    required this.code,
    this.title,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.religionId,
    required this.casteId,
    required this.category,
    required this.nationality,
    required this.motherTongue,
    required this.dob,
    this.placeOfBirth,
    required this.maritalStatusId,
    required this.marriageDate,
    required this.spouseName,
    required this.bloodGroup,
    required this.identificationMark,
    this.identificationMark1,
    this.eyesight,
    this.height,
    this.weight,
    required this.mobileNumber,
    required this.fathersName,
    required this.mothersName,
    required this.vehicleNo,
    required this.profilePath,
    this.presentAddress1,
    this.presentAddress2,
    this.presentAddressLandmark,
    this.presentPs,
    this.presentPo,
    required this.presentCity,
    required this.presentDistrict,
    required this.presentState,
    required this.presentPin,
    this.permanentAddress1,
    this.permanentAddress2,
    this.permanentAddress3,
    this.communicationAddress1,
    this.communicationAddressLandmark,
    this.communicationPs,
    this.communicationPo,
    this.communicationCity,
    this.communicationDistrict,
    this.communicationState,
    this.communicationPin,
    this.permanentAddressLandmark,
    this.permanentPs,
    this.permanentPo,
    required this.permanentCity,
    required this.permanentDistrict,
    required this.permanentState,
    required this.permanentPin,
    this.homeTownCity,
    this.homeTownDistrict,
    this.homeTownState,
    this.homeTownPin,
    this.distanceToHome,
    this.appointmentType,
    this.designationId,
    this.departmentId,
    this.paybandId,
    this.gradeId,
    this.bankAcNo,
    this.bankIfscNo,
    this.pfNo,
    this.esicNo,
    this.passportNo,
    this.panNo,
    this.datetimeOfJoining,
    this.dateOfRetirement,
    this.confirmDate,
    this.incrementMonth,
    required this.gender,
    this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      userId: json['user_id'],
      code: json['code'],
      title: json['title'],
      firstName: json['first_name'],
      middleName: json['middle_name'],
      lastName: json['last_name'],
      religionId: json['religion_id'],
      casteId: json['caste_id'],
      category: json['category'],
      nationality: json['nationality'],
      motherTongue: json['mother_tongue'],
      dob: DateTime.parse(json['dob']),
      placeOfBirth: json['place_of_birth'],
      maritalStatusId: json['marital_status_id'],
      marriageDate: DateTime.parse(json['marriage_date']),
      spouseName: json['spouse_name'],
      bloodGroup: json['blood_group'],
      identificationMark: json['identification_mark'],
      identificationMark1: json['identification_mark1'],
      eyesight: json['eyesight'],
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      mobileNumber: json['mobile_number'],
      fathersName: json['fathers_name'],
      mothersName: json['mothers_name'],
      vehicleNo: json['vehicle_no'],
      profilePath: json['profile_path'],
      presentAddress1: json['present_address_1'],
      presentAddress2: json['present_address_2'],
      presentAddressLandmark: json['present_address_landmark'],
      presentPs: json['present_ps'],
      presentPo: json['present_po'],
      presentCity: json['present_city'],
      presentDistrict: json['present_district'],
      presentState: json['present_state'],
      presentPin: json['present_pin'],
      permanentAddress1: json['permanent_address_1'],
      permanentAddress2: json['permanent_address_2'],
      permanentAddress3: json['permanent_address_3'],
      communicationAddress1: json['communication_address_1'],
      communicationAddressLandmark: json['communication_address_landmark'],
      communicationPs: json['communication_ps'],
      communicationPo: json['communication_po'],
      communicationCity: json['communication_city'],
      communicationDistrict: json['communication_district'],
      communicationState: json['communication_state'],
      communicationPin: json['communication_pin'],
      permanentAddressLandmark: json['permanent_address_landmark'],
      permanentPs: json['permanent_ps'],
      permanentPo: json['permanent_po'],
      permanentCity: json['permanent_city'],
      permanentDistrict: json['permanent_district'],
      permanentState: json['permanent_state'],
      permanentPin: json['permanent_pin'],
      homeTownCity: json['home_town_city'],
      homeTownDistrict: json['home_town_district'],
      homeTownState: json['home_town_state'],
      homeTownPin: json['home_town_pin'],
      distanceToHome: json['distance_to_home']?.toDouble(),
      appointmentType: json['appointment_type'],
      designationId: json['designation_id'],
      departmentId: json['department_id'],
      paybandId: json['payband_id'],
      gradeId: json['grade_id'],
      bankAcNo: json['bank_ac_no'],
      bankIfscNo: json['bank_ifsc_no'],
      pfNo: json['pf_no'],
      esicNo: json['esic_no'],
      passportNo: json['passport_no'],
      panNo: json['pan_no'],
      datetimeOfJoining: json['datetime_of_joining'] != null
          ? DateTime.parse(json['datetime_of_joining'])
          : null,
      dateOfRetirement: json['date_of_retirement'] != null
          ? DateTime.parse(json['date_of_retirement'])
          : null,
      confirmDate: json['confirm_date'] != null
          ? DateTime.parse(json['confirm_date'])
          : null,
      incrementMonth: json['increment_month'],
      gender: json['gender'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
    );
  }
}
