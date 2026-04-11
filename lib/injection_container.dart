import 'package:get_it/get_it.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'core/network/api_client.dart';
import 'presentation/bloc/auth_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton(() => ApiClient());

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => RegisterBiometric(sl()));
  sl.registerLazySingleton(() => GetChallenge(sl()));
  sl.registerLazySingleton(() => VerifyBiometric(sl()));
  sl.registerLazySingleton(() => CheckRegistration(sl()));
  sl.registerLazySingleton(() => GetSavedUserId(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // Cubit
  sl.registerFactory(() => AuthCubit(
    registerBiometric: sl(),
    getChallenge: sl(),
    verifyBiometric: sl(),
    checkRegistration: sl(),
    getSavedUserId: sl(),
    logoutUseCase: sl(),
  ));
}
