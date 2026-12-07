// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bahan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Bahan _$BahanFromJson(Map<String, dynamic> json) => Bahan(
  id: json['id'] as String?,
  name: json['name'] as String,
  stock: (json['stock'] as num).toInt(),
  inventory: json['inventory'],
);

Map<String, dynamic> _$BahanToJson(Bahan instance) => <String, dynamic>{
  'name': instance.name,
  'stock': instance.stock,
  'inventory': instance.inventory,
};
