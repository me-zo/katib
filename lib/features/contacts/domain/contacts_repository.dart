import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';

abstract class ContactsRepository {
  Future<Either<Failure, List<Contact>>> getContacts();
  Future<Either<Failure, int>> saveContact(ContactsCompanion contact);
  Future<Either<Failure, int>> deleteContact(int id);
}
