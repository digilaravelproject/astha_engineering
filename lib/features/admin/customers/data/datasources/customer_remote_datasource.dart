import '../models/customer_model.dart';

abstract class CustomerRemoteDataSource {
  Future<List<CustomerModel>> getCustomers();
  Future<bool> addCustomer(CustomerModel customer);
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final List<CustomerModel> _customers = [
    const CustomerModel(
      id: 'CUST-001',
      name: 'Tata Steel Systems',
      contactPerson: 'Suresh Kulkarni',
      email: 'suresh.kulkarni@tatasteel.com',
      phone: '+91 98201 44120',
      gstNumber: '27AABCU9603R1ZM',
      address: 'Plot 4, Industrial Growth Center, Jamshedpur, Jharkhand',
      totalSites: 6,
      totalEquipment: 42,
    ),
    const CustomerModel(
      id: 'CUST-002',
      name: 'Bharat Heavy Electricals Ltd. (BHEL)',
      contactPerson: 'Arun Mehra',
      email: 'arun.mehra@bhel.in',
      phone: '+91 98334 11200',
      gstNumber: '07AAACB0322G1ZZ',
      address: 'Heavy Electrical Equipment Plant, Ranipur, Haridwar, Uttarakhand',
      totalSites: 4,
      totalEquipment: 28,
    ),
    const CustomerModel(
      id: 'CUST-003',
      name: 'Larsen & Toubro Heavy Engg.',
      contactPerson: 'Vikram Joshi',
      email: 'v.joshi@larsentoubro.com',
      phone: '+91 98199 88776',
      gstNumber: '24AAACL0149C1ZM',
      address: 'AM Naik Heavy Engineering Complex, Hazira, Surat, Gujarat',
      totalSites: 5,
      totalEquipment: 35,
    ),
  ];

  @override
  Future<List<CustomerModel>> getCustomers() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _customers;
  }

  @override
  Future<bool> addCustomer(CustomerModel customer) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _customers.add(customer);
    return true;
  }
}
