import '../models/site_model.dart';

abstract class SiteRemoteDataSource {
  Future<List<SiteModel>> getSites();
  Future<bool> addSite(SiteModel site);
}

class SiteRemoteDataSourceImpl implements SiteRemoteDataSource {
  final List<SiteModel> _sites = [
    const SiteModel(
      id: 'SITE-001',
      name: 'Jamshedpur Plant B',
      customerId: 'CUST-001',
      customerName: 'Tata Steel Systems',
      address: 'Industrial Area Phase 2, Jamshedpur',
      state: 'Jharkhand',
      totalEquipment: 14,
      status: 'Active',
      latitude: 22.8046,
      longitude: 86.2029,
    ),
    const SiteModel(
      id: 'SITE-002',
      name: 'Kalinganagar Cold Rolling Mill',
      customerId: 'CUST-001',
      customerName: 'Tata Steel Systems',
      address: 'Duburi, Jajpur District',
      state: 'Odisha',
      totalEquipment: 18,
      status: 'Active',
      latitude: 20.9628,
      longitude: 86.0886,
    ),
    const SiteModel(
      id: 'SITE-003',
      name: 'Hazira Boiler Bay 4',
      customerId: 'CUST-003',
      customerName: 'Larsen & Toubro Heavy Engg.',
      address: 'Hazira Coastal Highway, Surat',
      state: 'Gujarat',
      totalEquipment: 22,
      status: 'Active',
      latitude: 21.1147,
      longitude: 72.6517,
    ),
  ];

  @override
  Future<List<SiteModel>> getSites() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _sites;
  }

  @override
  Future<bool> addSite(SiteModel site) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _sites.add(site);
    return true;
  }
}
