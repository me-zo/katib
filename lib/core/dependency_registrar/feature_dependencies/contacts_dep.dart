import 'package:get_it/get_it.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/data/contacts_local_source.dart';
import 'package:katib/features/contacts/data/contacts_repository_impl.dart';
import 'package:katib/features/contacts/domain/contacts_repository.dart';
import 'package:katib/features/contacts/domain/contacts_use_cases.dart';
import 'package:katib/features/contacts/presentation/contacts_provider.dart';

void contactsDependencies(GetIt sl) {
  sl.registerLazySingleton<ContactsLocalSource>(
    () => ContactsLocalSource(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<ContactsRepository>(
    () => ContactsRepositoryImpl(sl<ContactsLocalSource>()),
  );

  sl.registerFactory<GetContacts>(
    () => GetContacts(sl<ContactsRepository>()),
  );
  sl.registerFactory<SaveContact>(
    () => SaveContact(sl<ContactsRepository>()),
  );
  sl.registerFactory<DeleteContact>(
    () => DeleteContact(sl<ContactsRepository>()),
  );
  sl.registerFactory<ContactsProvider>(
    () => ContactsProvider(
      getContacts: sl<GetContacts>(),
      saveContact: sl<SaveContact>(),
      deleteContact: sl<DeleteContact>(),
    ),
  );
}
