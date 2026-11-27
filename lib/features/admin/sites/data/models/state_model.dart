import '../../domain/entities/state_entity.dart';

class StateModel extends StateEntity {
  const StateModel({
    required super.id,
    required super.name,
    super.lgdCode,
    super.type,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      lgdCode: json['lgd_code']?.toString(),
      type: json['type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lgd_code': lgdCode,
      'type': type,
    };
  }
}
