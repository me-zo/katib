import 'package:get_it/get_it.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/data/contract_local_source.dart';
import 'package:katib/features/contract/data/contract_repository_impl.dart';
import 'package:katib/features/contract/domain/contract_repository.dart';
import 'package:katib/features/contract/domain/contract_use_cases.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';

void contractDependencies(GetIt sl) {
  // Data
  sl.registerLazySingleton<ContractLocalSource>(
    () => ContractLocalSource(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<ContractRepository>(
    () => ContractRepositoryImpl(sl<ContractLocalSource>()),
  );

  // Use Cases
  sl.registerFactory<GetContracts>(
    () => GetContracts(sl<ContractRepository>()),
  );
  sl.registerFactory<GetContractById>(
    () => GetContractById(sl<ContractRepository>()),
  );
  sl.registerFactory<GetContractParties>(
    () => GetContractParties(sl<ContractRepository>()),
  );
  sl.registerFactory<SaveContractParty>(
    () => SaveContractParty(sl<ContractRepository>()),
  );
  sl.registerFactory<DeleteContractParty>(
    () => DeleteContractParty(sl<ContractRepository>()),
  );
  sl.registerFactory<CreateContract>(
    () => CreateContract(sl<ContractRepository>()),
  );
  sl.registerFactory<UpdateContract>(
    () => UpdateContract(sl<ContractRepository>()),
  );
  sl.registerFactory<DeleteContract>(
    () => DeleteContract(sl<ContractRepository>()),
  );

  // Presentation
  sl.registerFactory<ContractProvider>(
    () => ContractProvider(
      getContracts: sl<GetContracts>(),
      getContractById: sl<GetContractById>(),
      getContractParties: sl<GetContractParties>(),
      saveContractParty: sl<SaveContractParty>(),
      deleteContractParty: sl<DeleteContractParty>(),
      createContract: sl<CreateContract>(),
      updateContract: sl<UpdateContract>(),
      deleteContract: sl<DeleteContract>(),
    ),
  );
}
