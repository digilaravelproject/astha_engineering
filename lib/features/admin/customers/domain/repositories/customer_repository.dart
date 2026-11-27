import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/sites/domain/repositories/site_repository.dart';
import '../../domain/entities/customer_entity.dart';

typedef CustomerListResult = ({
  List<CustomerEntity> customers,
  int currentPage,
  int lastPage,
  int total,
  Failure? failure,
});

abstract class CustomerRepository {
  Future<CustomerListResult> getCustomers({
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<CustomerListResult> searchCustomers({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<({CustomerEntity? customer, Failure? failure})> getCustomerById(String id);

  Future<SiteListResult> getCustomerSites({
    required String customerId,
    int page = 1,
    int perPage = 15,
  });

  Future<({CustomerEntity? customer, String? message, Failure? failure})> addCustomer(
    CustomerEntity customer,
  );

  Future<({CustomerEntity? customer, String? message, Failure? failure})> updateCustomer(
    CustomerEntity customer,
  );

  Future<({bool success, String? message, Failure? failure})> deleteCustomer(String id);
}
