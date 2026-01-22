// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_content_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OfflineContentModelAdapter extends TypeAdapter<OfflineContentModel> {
  @override
  final int typeId = 2;

  @override
  OfflineContentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OfflineContentModel(
      contentId: fields[0] as String,
      type: fields[1] as String,
      url: fields[2] as String,
      size: fields[3] as int,
      cachedDate: fields[4] as String,
      data: fields[5] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, OfflineContentModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.contentId)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.url)
      ..writeByte(3)
      ..write(obj.size)
      ..writeByte(4)
      ..write(obj.cachedDate)
      ..writeByte(5)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineContentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
