import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/error_handler.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/data/contacts_local_source.dart';
import 'package:katib/features/contacts/domain/contacts_repository.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  final ContactsLocalSource _localSource;

  ContactsRepositoryImpl(this._localSource);

  @override
  Future<Either<Failure, List<Contact>>> getContacts() {
    return ErrorHandler.handleFuture(() async {
      final contacts = await _localSource.getContacts();
      return Right(contacts);
    });
  }

  @override
  Future<Either<Failure, int>> saveContact(ContactsCompanion contact) {
    return ErrorHandler.handleFuture(() async {
      final id = await _localSource.saveContact(contact);
      return Right(id);
    });
  }

  @override
  Future<Either<Failure, int>> deleteContact(int id) {
    return ErrorHandler.handleFuture(() async {
      final result = await _localSource.deleteContact(id);
      return Right(result);
    });
  }
}
