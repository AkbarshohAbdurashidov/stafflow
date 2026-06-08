import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'services/location_service.dart';
import 'services/token_service.dart';
import '../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../features/attendance/domain/repositories/attendance_repository.dart';
import '../features/finance/data/repositories/finance_repository_impl.dart';
import '../features/finance/domain/repositories/finance_repository.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/data/repositories/user_repository_impl.dart';
import '../features/auth/domain/repositories/user_repository.dart';
import '../features/notifications/data/repositories/notification_repository_impl.dart';
import '../features/notifications/domain/repositories/notification_repository.dart';
import '../features/shifts/data/repositories/shift_repository_impl.dart';
import '../features/shifts/domain/repositories/shift_repository.dart';
import '../features/rbac/data/repositories/rbac_repository_impl.dart';
import '../features/rbac/domain/repositories/rbac_repository.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => const FlutterSecureStorage());

  // Services
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => TokenService(sl()));

  // Repositories
  sl.registerLazySingleton<AttendanceRepository>(
      () => AttendanceRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<FinanceRepository>(
      () => FinanceRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<ShiftRepository>(
      () => ShiftRepositoryImpl(client: sl(), tokenService: sl()));
  sl.registerLazySingleton<RbacRepository>(
      () => RbacRepositoryImpl(client: sl(), tokenService: sl()));
}