import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/officer_entity.dart';
import '../repositories/officer_repository.dart';

class GetOfficersUseCase {
  final OfficerRepository repository;
  GetOfficersUseCase(this.repository);

  Future<({List<OfficerEntity> officers, Failure? failure})> call() async {
    return await repository.getOfficers();
  }
}

class AddOfficerUseCase {
  final OfficerRepository repository;
  AddOfficerUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(OfficerEntity officer) async {
    return await repository.addOfficer(officer);
  }
}
