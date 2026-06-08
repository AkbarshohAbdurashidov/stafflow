import '../entities/employee.dart';

/// Login chog'ida backend yangi qurilma aniqlasa shu exception chiqariladi.
/// [tempAuthToken] OTP tasdiqlash uchun kerak.
class OtpRequiredException implements Exception {
  final String tempAuthToken;
  final String otp;
  OtpRequiredException(this.tempAuthToken, this.otp);
}

abstract class AuthRepository {
  Future<Employee> login(String identifier, String password);
  Future<void> logout();
  Future<Employee?> getCurrentUser();
  Future<Employee> updateProfile({String? name, String? email, String? phone});
  Future<Employee> verifyOtp(String tempAuthToken, String otp);
}