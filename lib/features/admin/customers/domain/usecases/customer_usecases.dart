import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

class GetCustomersUseCase {
  final CustomerRepository repository;
  GetCustomersUseCase(this.repository);

  Future<({List<CustomerEntity> customers, Failure? failure})> call() async {
    return await repository.getCustomers();
  }
}

class AddCustomerUseCase {
  final CustomerRepository repository;
  AddCustomerUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(CustomerEntity customer) async {
    return await repository.addCustomer(customer);
  }
}
