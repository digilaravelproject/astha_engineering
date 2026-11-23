import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/customer_entity.dart';

abstract class CustomerRepository {
  Future<({List<CustomerEntity> customers, Failure? failure})> getCustomers();
  Future<({bool success, Failure? failure})> addCustomer(CustomerEntity customer);
}
