import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/auth_local_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/biometric_usecases.dart';
import 'domain/usecases/login_with_biometric.dart';
import 'domain/usecases/login_with_pin.dart';
import 'domain/usecases/setup_pin.dart';
import 'presentation/bloc/auth_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => LocalAuthentication());

  // Data Sources
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      sharedPreferences: sl(),
      localAuth: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(localDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => LoginWithPin(sl()));
  sl.registerLazySingleton(() => LoginWithBiometric(sl()));
  sl.registerLazySingleton(() => SetupPin(sl()));
  sl.registerLazySingleton(() => CheckPinSet(sl()));
  sl.registerLazySingleton(() => CheckBiometricAvailability(sl()));
  sl.registerLazySingleton(() => CheckBiometricEnabled(sl()));
  sl.registerLazySingleton(() => EnableBiometric(sl()));

  // Cubits
  sl.registerFactory(
    () => AuthCubit(
      loginWithPin: sl(),
      loginWithBiometric: sl(),
      setupPin: sl(),
      checkPinSet: sl(),
      checkBiometricAvailability: sl(),
      checkBiometricEnabled: sl(),
      enableBiometric: sl(),
    ),
  );
}
