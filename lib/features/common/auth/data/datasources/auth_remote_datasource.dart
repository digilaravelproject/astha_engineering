import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
    required String roleCode,
  });

  Future<UserModel> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
  });

  Future<bool> forgotPassword({required String email});

  Future<bool> verifyOtp({required String email, required String otp});

  Future<bool> resetPassword({required String email, required String newPassword});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    required String roleCode,
  }) async {
    // Simulated realistic response matching Stitch prototype designs
    await Future.delayed(const Duration(milliseconds: 500));

    if (roleCode == 'officer') {
      return const UserModel(
        id: 'AE-OFF-018',
        name: 'Rajesh Nair',
        email: 'rajesh.nair@asthaengineering.in',
        roleCode: 'officer',
        role: UserRole.inspectionOfficer,
        phone: '+91 98201 44120',
        employeeCode: 'AE-OFF-018',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      );
    } else if (roleCode == 'customer') {
      return const UserModel(
        id: 'AE-CUST-104',
        name: 'Vikram Roy',
        email: 'vikram.roy@tatasteel.com',
        roleCode: 'customer',
        role: UserRole.customer,
        phone: '+91 98112 33445',
        companyName: 'Tata Steel Systems',
        avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      );
    } else {
      return const UserModel(
        id: 'AE-ADM-001',
        name: 'Vikramaditya Deshmukh',
        email: 'vikram.deshmukh@asthaengineering.in',
        roleCode: 'admin',
        role: UserRole.admin,
        phone: '+91 22 4092 8800',
        employeeCode: 'AE-ADM-001',
        avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      );
    }
  }

  @override
  Future<UserModel> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return UserModel(
      id: employeeCode.isNotEmpty ? employeeCode : 'AE-ADM-099',
      name: name,
      email: email,
      roleCode: 'admin',
      role: UserRole.admin,
      phone: phone,
      companyName: companyName,
      employeeCode: employeeCode,
      avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
    );
  }

  @override
  Future<bool> forgotPassword({required String email}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return true;
  }

  @override
  Future<bool> verifyOtp({required String email, required String otp}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return otp == '1234' || otp.length == 4;
  }

  @override
  Future<bool> resetPassword({required String email, required String newPassword}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return true;
  }
}
