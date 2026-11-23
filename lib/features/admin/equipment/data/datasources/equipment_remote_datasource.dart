import '../models/equipment_model.dart';

abstract class EquipmentRemoteDataSource {
  Future<List<EquipmentModel>> getEquipment();
  Future<bool> addEquipment(EquipmentModel equipment);
}

class EquipmentRemoteDataSourceImpl implements EquipmentRemoteDataSource {
  final List<EquipmentModel> _equipment = [
    const EquipmentModel(
      id: 'EQ-1042',
      name: 'Rotary Screw Compressor',
      equipmentCode: 'AE-EQ-1042',
      serialNumber: 'RSC-9921-2023',
      customerId: 'CUST-001',
      customerName: 'Tata Steel Systems',
      siteId: 'SITE-001',
      siteName: 'Jamshedpur Plant B',
      category: 'Air Compression',
      manufacturer: 'Atlas Copco India',
      installationDate: '12 Jan 2023',
      status: 'Operational',
      condition: 'Good',
      lastInspectionDate: '15 Aug 2026',
      nextInspectionDate: '25 Nov 2026',
      specifications: {
        'Capacity': '75 kW / 100 HP',
        'Working Pressure': '8.5 bar',
        'Cooling': 'Air Cooled',
      },
    ),
    const EquipmentModel(
      id: 'EQ-1043',
      name: 'High-Pressure Steam Boiler',
      equipmentCode: 'AE-EQ-1043',
      serialNumber: 'BOILER-HP-0881',
      customerId: 'CUST-003',
      customerName: 'Larsen & Toubro Heavy Engg.',
      siteId: 'SITE-003',
      siteName: 'Hazira Boiler Bay 4',
      category: 'Boilers',
      manufacturer: 'Thermax India',
      installationDate: '04 Mar 2022',
      status: 'Operational',
      condition: 'Good',
      lastInspectionDate: '21 Nov 2026',
      nextInspectionDate: '21 Dec 2026',
      specifications: {
        'Capacity': '10 Tonnes/hr',
        'Design Pressure': '25 kg/cm²',
        'Fuel': 'Natural Gas',
      },
    ),
    const EquipmentModel(
      id: 'EQ-1044',
      name: 'Slurry Transfer Pump 45kW',
      equipmentCode: 'AE-EQ-1044',
      serialNumber: 'STP-45-778',
      customerId: 'CUST-001',
      customerName: 'Tata Steel Systems',
      siteId: 'SITE-002',
      siteName: 'Kalinganagar Cold Rolling Mill',
      category: 'Pumps',
      manufacturer: 'Kirloskar Brothers Ltd.',
      installationDate: '20 Jul 2022',
      status: 'Maintenance',
      condition: 'Moderate',
      lastInspectionDate: '10 Nov 2026',
      nextInspectionDate: '30 Nov 2026',
      specifications: {
        'Flow Rate': '450 m³/hr',
        'Head': '48 meters',
        'Impeller': 'High Chrome Alloy',
      },
    ),
    const EquipmentModel(
      id: 'EQ-1045',
      name: 'Hydraulic Press 500T',
      equipmentCode: 'AE-EQ-1045',
      serialNumber: 'HP-500-2021',
      customerId: 'CUST-002',
      customerName: 'Bharat Heavy Electricals Ltd. (BHEL)',
      siteId: 'SITE-004',
      siteName: 'Haridwar Turbine Shop',
      category: 'Presses',
      manufacturer: 'HMT Machine Tools',
      installationDate: '18 Nov 2021',
      status: 'Critical',
      condition: 'Critical',
      lastInspectionDate: '05 Nov 2026',
      nextInspectionDate: '24 Nov 2026',
      specifications: {
        'Capacity': '500 Metric Tonnes',
        'Stroke': '800 mm',
        'Hydraulic Oil': 'ISO VG 68',
      },
    ),
  ];

  @override
  Future<List<EquipmentModel>> getEquipment() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _equipment;
  }

  @override
  Future<bool> addEquipment(EquipmentModel equipment) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _equipment.add(equipment);
    return true;
  }
}
