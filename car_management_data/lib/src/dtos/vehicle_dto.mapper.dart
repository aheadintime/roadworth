// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'vehicle_dto.dart';

class VehicleDtoMapper extends ClassMapperBase<VehicleDto> {
  VehicleDtoMapper._();

  static VehicleDtoMapper? _instance;
  static VehicleDtoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = VehicleDtoMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'VehicleDto';

  static String _$id(VehicleDto v) => v.id;
  static const Field<VehicleDto, String> _f$id = Field('id', _$id);
  static String _$make(VehicleDto v) => v.make;
  static const Field<VehicleDto, String> _f$make = Field('make', _$make);
  static String _$model(VehicleDto v) => v.model;
  static const Field<VehicleDto, String> _f$model = Field('model', _$model);
  static int _$year(VehicleDto v) => v.year;
  static const Field<VehicleDto, int> _f$year = Field('year', _$year);
  static String _$plate(VehicleDto v) => v.plate;
  static const Field<VehicleDto, String> _f$plate = Field('plate', _$plate);
  static String _$vin(VehicleDto v) => v.vin;
  static const Field<VehicleDto, String> _f$vin = Field('vin', _$vin);
  static int _$startingOdometer(VehicleDto v) => v.startingOdometer;
  static const Field<VehicleDto, int> _f$startingOdometer = Field(
    'startingOdometer',
    _$startingOdometer,
  );
  static String _$nickname(VehicleDto v) => v.nickname;
  static const Field<VehicleDto, String> _f$nickname = Field(
    'nickname',
    _$nickname,
  );

  @override
  final MappableFields<VehicleDto> fields = const {
    #id: _f$id,
    #make: _f$make,
    #model: _f$model,
    #year: _f$year,
    #plate: _f$plate,
    #vin: _f$vin,
    #startingOdometer: _f$startingOdometer,
    #nickname: _f$nickname,
  };

  static VehicleDto _instantiate(DecodingData data) {
    return VehicleDto(
      id: data.dec(_f$id),
      make: data.dec(_f$make),
      model: data.dec(_f$model),
      year: data.dec(_f$year),
      plate: data.dec(_f$plate),
      vin: data.dec(_f$vin),
      startingOdometer: data.dec(_f$startingOdometer),
      nickname: data.dec(_f$nickname),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static VehicleDto fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<VehicleDto>(map);
  }

  static VehicleDto fromJson(String json) {
    return ensureInitialized().decodeJson<VehicleDto>(json);
  }
}

mixin VehicleDtoMappable {
  String toJson() {
    return VehicleDtoMapper.ensureInitialized().encodeJson<VehicleDto>(
      this as VehicleDto,
    );
  }

  Map<String, dynamic> toMap() {
    return VehicleDtoMapper.ensureInitialized().encodeMap<VehicleDto>(
      this as VehicleDto,
    );
  }

  VehicleDtoCopyWith<VehicleDto, VehicleDto, VehicleDto> get copyWith =>
      _VehicleDtoCopyWithImpl<VehicleDto, VehicleDto>(
        this as VehicleDto,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return VehicleDtoMapper.ensureInitialized().stringifyValue(
      this as VehicleDto,
    );
  }

  @override
  bool operator ==(Object other) {
    return VehicleDtoMapper.ensureInitialized().equalsValue(
      this as VehicleDto,
      other,
    );
  }

  @override
  int get hashCode {
    return VehicleDtoMapper.ensureInitialized().hashValue(this as VehicleDto);
  }
}

extension VehicleDtoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, VehicleDto, $Out> {
  VehicleDtoCopyWith<$R, VehicleDto, $Out> get $asVehicleDto =>
      $base.as((v, t, t2) => _VehicleDtoCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class VehicleDtoCopyWith<$R, $In extends VehicleDto, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? make,
    String? model,
    int? year,
    String? plate,
    String? vin,
    int? startingOdometer,
    String? nickname,
  });
  VehicleDtoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _VehicleDtoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, VehicleDto, $Out>
    implements VehicleDtoCopyWith<$R, VehicleDto, $Out> {
  _VehicleDtoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<VehicleDto> $mapper =
      VehicleDtoMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? make,
    String? model,
    int? year,
    String? plate,
    String? vin,
    int? startingOdometer,
    String? nickname,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (make != null) #make: make,
      if (model != null) #model: model,
      if (year != null) #year: year,
      if (plate != null) #plate: plate,
      if (vin != null) #vin: vin,
      if (startingOdometer != null) #startingOdometer: startingOdometer,
      if (nickname != null) #nickname: nickname,
    }),
  );
  @override
  VehicleDto $make(CopyWithData data) => VehicleDto(
    id: data.get(#id, or: $value.id),
    make: data.get(#make, or: $value.make),
    model: data.get(#model, or: $value.model),
    year: data.get(#year, or: $value.year),
    plate: data.get(#plate, or: $value.plate),
    vin: data.get(#vin, or: $value.vin),
    startingOdometer: data.get(#startingOdometer, or: $value.startingOdometer),
    nickname: data.get(#nickname, or: $value.nickname),
  );

  @override
  VehicleDtoCopyWith<$R2, VehicleDto, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _VehicleDtoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

