
class UserModel {
  final String? id;
  final String? name;
  final String? email;
  final String? mobile;
  final String? status;
  final String? role;

  UserModel({
    this.id,
    this.name,
    this.email,
    this.mobile,
    this.status,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      mobile: json['phone']?.toString(),
      status: json['status']?.toString(),
      role: json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': mobile,
      'status': status,
      'role': role,
    };
  }
}
