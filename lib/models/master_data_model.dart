class MasterDataModel {
  final List<Department> departments;
  final List<Designation> designations;
  final List<DepartmentSection> departmentSections;

  MasterDataModel({
    required this.departments,
    required this.designations,
    required this.departmentSections,
  });

  factory MasterDataModel.fromJson(Map<String, dynamic> json) {
    return MasterDataModel(
      departments: (json['department'] as List)
          .map((dept) => Department.fromJson(dept))
          .toList(),
      designations: (json['designation'] as List)
          .map((desig) => Designation.fromJson(desig))
          .toList(),
      departmentSections: (json['department_section'] as List)
          .map((section) => DepartmentSection.fromJson(section))
          .toList(),
    );
  }
}

class Department {
  final int id;
  final String name;

  Department({required this.id, required this.name});

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'],
      name: json['name'],
    );
  }
}

class Designation {
  final int id;
  final String name;

  Designation({required this.id, required this.name});

  factory Designation.fromJson(Map<String, dynamic> json) {
    return Designation(
      id: json['id'],
      name: json['name'],
    );
  }
}

class DepartmentSection {
  final int id;
  final int departmentId;
  final String name;

  DepartmentSection({
    required this.id,
    required this.departmentId,
    required this.name,
  });

  factory DepartmentSection.fromJson(Map<String, dynamic> json) {
    return DepartmentSection(
      id: json['id'],
      departmentId: json['department_id'],
      name: json['name'],
    );
  }
}
