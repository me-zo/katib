import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/domain/contacts_repository.dart';

class GetContacts {
  final ContactsRepository _repository;

  GetContacts(this._repository);

  Future<Either<Failure, List<Contact>>> call() => _repository.getContacts();
}

class SaveContact {
  final ContactsRepository _repository;

  SaveContact(this._repository);

  Future<Either<Failure, int>> call(ContactsCompanion contact) =>
      _repository.saveContact(contact);
}

class DeleteContact {
  final ContactsRepository _repository;

  DeleteContact(this._repository);

  Future<Either<Failure, int>> call(int id) => _repository.deleteContact(id);
}
