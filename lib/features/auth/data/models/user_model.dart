import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel(
      {required super.id, required super.email, required super.displayName});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        displayName: json['display_name'] as String,
      );
}
