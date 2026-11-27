import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/domain/repositories/site_repository.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_remote_datasource.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource remoteDataSource;

  CustomerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<CustomerListResult> getCustomers({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.getCustomers(
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        customers: <CustomerEntity>[...res.customers],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        customers: <CustomerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        customers: <CustomerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<CustomerListResult> searchCustomers({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.searchCustomers(
        query: query,
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        customers: <CustomerEntity>[...res.customers],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        customers: <CustomerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        customers: <CustomerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({CustomerEntity? customer, Failure? failure})> getCustomerById(
    String id,
  ) async {
    try {
      final customer = await remoteDataSource.getCustomerById(id);
      return (customer: customer, failure: null);
    } on ServerException catch (e) {
      return (customer: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (customer: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<SiteListResult> getCustomerSites({
    required String customerId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.getCustomerSites(
        customerId: customerId,
        page: page,
        perPage: perPage,
      );
      return (
        sites: <SiteEntity>[...res.sites],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({CustomerEntity? customer, String? message, Failure? failure})> addCustomer(
    CustomerEntity customer,
  ) async {
    try {
      final model = CustomerModel.fromEntity(customer);
      final res = await remoteDataSource.addCustomer(model);
      return (customer: res.customer, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (customer: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (
        customer: null,
        message: null,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({CustomerEntity? customer, String? message, Failure? failure})> updateCustomer(
    CustomerEntity customer,
  ) async {
    try {
      final model = CustomerModel.fromEntity(customer);
      final res = await remoteDataSource.updateCustomer(model);
      return (customer: res.customer, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (customer: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (
        customer: null,
        message: null,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({bool success, String? message, Failure? failure})> deleteCustomer(
    String id,
  ) async {
    try {
      final message = await remoteDataSource.deleteCustomer(id);
      return (success: true, message: message, failure: null);
    } on ServerException catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.toString()));
    }
  }
}
