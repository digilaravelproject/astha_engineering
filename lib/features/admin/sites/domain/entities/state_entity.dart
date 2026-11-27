import 'package:equatable/equatable.dart';

class StateEntity extends Equatable {
  final String id;
  final String name;
  final String? lgdCode;
  final String? type;

  const StateEntity({
    required this.id,
    required this.name,
    this.lgdCode,
    this.type,
  });

  @override
  List<Object?> get props => [id, name, lgdCode, type];
}
