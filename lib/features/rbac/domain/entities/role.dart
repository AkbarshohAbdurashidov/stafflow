import 'permission.dart';

class Role {
  final int id;
  final String name;
  final String? description;
  final List<Permission> permissions;

  const Role({
    required this.id,
    required this.name,
    this.description,
    this.permissions = const [],
  });
}