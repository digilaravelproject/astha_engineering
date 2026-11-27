import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/sites/domain/repositories/site_repository.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

class GetCustomersUseCase {
  final CustomerRepository repository;
  GetCustomersUseCase(this.repository);

  Future<CustomerListResult> call({
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.getCustomers(
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class SearchCustomersUseCase {
  final CustomerRepository repository;
  SearchCustomersUseCase(this.repository);

  Future<CustomerListResult> call({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.searchCustomers(
      query: query,
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class GetCustomerByIdUseCase {
  final CustomerRepository repository;
  GetCustomerByIdUseCase(this.repository);

  Future<({CustomerEntity? customer, Failure? failure})> call(String id) {
    return repository.getCustomerById(id);
  }
}

class GetCustomerSitesUseCase {
  final CustomerRepository repository;
  GetCustomerSitesUseCase(this.repository);

  Future<SiteListResult> call({
    required String customerId,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.getCustomerSites(
      customerId: customerId,
      page: page,
      perPage: perPage,
    );
  }
}

class AddCustomerUseCase {
  final CustomerRepository repository;
  AddCustomerUseCase(this.repository);

  Future<({CustomerEntity? customer, String? message, Failure? failure})> call(
    CustomerEntity customer,
  ) {
    return repository.addCustomer(customer);
  }
}

class UpdateCustomerUseCase {
  final CustomerRepository repository;
  UpdateCustomerUseCase(this.repository);

  Future<({CustomerEntity? customer, String? message, Failure? failure})> call(
    CustomerEntity customer,
  ) {
    return repository.updateCustomer(customer);
  }
}

class DeleteCustomerUseCase {
  final CustomerRepository repository;
  DeleteCustomerUseCase(this.repository);

  Future<({bool success, String? message, Failure? failure})> call(String id) {
    return repository.deleteCustomer(id);
  }
}
