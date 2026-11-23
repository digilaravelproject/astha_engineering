import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_remote_datasource.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource remoteDataSource;

  CustomerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<CustomerEntity> customers, Failure? failure})> getCustomers() async {
    try {
      final res = await remoteDataSource.getCustomers();
      return (customers: <CustomerEntity>[...res], failure: null);
    } catch (e) {
      return (customers: <CustomerEntity>[], failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> addCustomer(CustomerEntity customer) async {
    try {
      final model = CustomerModel(
        id: customer.id,
        name: customer.name,
        contactPerson: customer.contactPerson,
        email: customer.email,
        phone: customer.phone,
        gstNumber: customer.gstNumber,
        address: customer.address,
        totalSites: customer.totalSites,
        totalEquipment: customer.totalEquipment,
      );
      final res = await remoteDataSource.addCustomer(model);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
