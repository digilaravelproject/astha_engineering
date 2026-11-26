import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/equipment_template_model.dart';

abstract class EquipmentTemplateLocalDataSource {
  Future<List<EquipmentTemplateModel>> loadTemplates();
  Future<EquipmentTemplateModel?> loadTemplateById(String id);
}

class EquipmentTemplateLocalDataSourceImpl implements EquipmentTemplateLocalDataSource {
  static const String _assetPath = 'assets/data/equipment_checklist_templates.json';
  List<EquipmentTemplateModel>? _cachedTemplates;

  @override
  Future<List<EquipmentTemplateModel>> loadTemplates() async {
    if (_cachedTemplates != null && _cachedTemplates!.isNotEmpty) {
      return _cachedTemplates!;
    }

    final jsonString = await rootBundle.loadString(_assetPath);
    final Map<String, dynamic> data = jsonDecode(jsonString) as Map<String, dynamic>;
    final List<dynamic> list = data['templates'] as List<dynamic>? ?? [];

    _cachedTemplates = list.map((item) => EquipmentTemplateModel.fromJson(item as Map<String, dynamic>)).toList();
    return _cachedTemplates!;
  }

  @override
  Future<EquipmentTemplateModel?> loadTemplateById(String id) async {
    final templates = await loadTemplates();
    try {
      return templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return templates.isNotEmpty ? templates.first : null;
    }
  }
}
