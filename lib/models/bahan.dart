import 'package:json_annotation/json_annotation.dart';

part 'bahan.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Bahan {
  const Bahan({
    this.id,
    required this.name,
    required this.stock,
    this.inventory,
  });

  factory Bahan.fromJson(Map<String, dynamic> json) =>
    _$BahanFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String name;
  final int stock;
  final dynamic inventory;

  Map<String, dynamic> toJson() => _$BahanToJson(this);
}