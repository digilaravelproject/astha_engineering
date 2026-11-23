import '../models/officer_model.dart';

abstract class OfficerRemoteDataSource {
  Future<List<OfficerModel>> getOfficers();
  Future<bool> addOfficer(OfficerModel officer);
}

class OfficerRemoteDataSourceImpl implements OfficerRemoteDataSource {
  final List<OfficerModel> _officers = [
    const OfficerModel(
      id: 'OFF-018',
      name: 'Rajesh Nair',
      officerCode: 'AE-OFF-018',
      email: 'rajesh.nair@asthaengineering.in',
      phone: '+91 98201 44120',
      activeInspectionsCount: 3,
      completedCount: 142,
      status: 'Active',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
    ),
    const OfficerModel(
      id: 'OFF-004',
      name: 'Priya Deshpande',
      officerCode: 'AE-OFF-004',
      email: 'priya.d@asthaengineering.in',
      phone: '+91 98190 11223',
      activeInspectionsCount: 2,
      completedCount: 98,
      status: 'Active',
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    ),
    const OfficerModel(
      id: 'OFF-012',
      name: 'Amit Verma',
      officerCode: 'AE-OFF-012',
      email: 'amit.verma@asthaengineering.in',
      phone: '+91 97110 99887',
      activeInspectionsCount: 4,
      completedCount: 114,
      status: 'Active',
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
    ),
  ];

  @override
  Future<List<OfficerModel>> getOfficers() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _officers;
  }

  @override
  Future<bool> addOfficer(OfficerModel officer) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _officers.add(officer);
    return true;
  }
}
