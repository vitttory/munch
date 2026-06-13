import 'package:freezed_annotation/freezed_annotation.dart';

part 'storage.freezed.dart';
part 'storage.g.dart';

enum StorageType {
  fridge,
  freezer,
  cabinet,
  pantry,
}

@freezed
class Storage with _$Storage {
  const Storage._();

  const factory Storage({
    required String id,
    required String spaceId,
    required String name,
    required StorageType type,
  }) = _Storage;

  factory Storage.fromJson(Map<String, dynamic> json) => _$StorageFromJson(json);
}
