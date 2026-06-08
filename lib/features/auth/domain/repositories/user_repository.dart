import '../entities/employee.dart';
import 'dart:io';

abstract class UserRepository {
  Future<List<Employee>> getAllUsers();
  Future<Employee> createUser(Employee employee, String password);
  Future<Employee> updateProfile(Map<String, dynamic> data);
  Future<Employee> updateEmployee(String employeeId, Map<String, dynamic> data);
  Future<void> changePassword(String oldPassword, String newPassword);
  Future<String> uploadAvatar(File imageFile);
}
