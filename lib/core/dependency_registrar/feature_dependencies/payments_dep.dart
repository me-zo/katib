import 'package:get_it/get_it.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/payments/data/payments_local_source.dart';
import 'package:katib/features/payments/data/payments_repository_impl.dart';
import 'package:katib/features/payments/domain/payments_repository.dart';
import 'package:katib/features/payments/domain/payments_use_cases.dart';
import 'package:katib/features/payments/presentation/payments_provider.dart';

void paymentsDependencies(GetIt sl) {
  sl.registerLazySingleton<PaymentsLocalSource>(
    () => PaymentsLocalSource(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<PaymentsRepository>(
    () => PaymentsRepositoryImpl(sl<PaymentsLocalSource>()),
  );
  sl.registerFactory(() => GetAllPayments(sl<PaymentsRepository>()));
  sl.registerFactory(() => GetContractPayments(sl<PaymentsRepository>()));
  sl.registerFactory(() => RecordPayment(sl<PaymentsRepository>()));
  sl.registerFactory(() => DeletePayment(sl<PaymentsRepository>()));
  sl.registerFactory(
    () => PaymentsProvider(
      getAllPayments: sl<GetAllPayments>(),
      getContractPayments: sl<GetContractPayments>(),
      recordPayment: sl<RecordPayment>(),
      deletePayment: sl<DeletePayment>(),
    ),
  );
}
