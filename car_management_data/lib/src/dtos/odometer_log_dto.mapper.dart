// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'odometer_log_dto.dart';

class OdometerLogDtoMapper extends ClassMapperBase<OdometerLogDto> {
  OdometerLogDtoMapper._();

  static OdometerLogDtoMapper? _instance;
  static OdometerLogDtoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OdometerLogDtoMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'OdometerLogDto';

  static String _$id(OdometerLogDto v) => v.id;
  static const Field<OdometerLogDto, String> _f$id = Field('id', _$id);
  static String _$vehicleId(OdometerLogDto v) => v.vehicleId;
  static const Field<OdometerLogDto, String> _f$vehicleId = Field(
    'vehicleId',
    _$vehicleId,
  );
  static DateTime _$date(OdometerLogDto v) => v.date;
  static const Field<OdometerLogDto, DateTime> _f$date = Field('date', _$date);
  static int _$odometerValue(OdometerLogDto v) => v.odometerValue;
  static const Field<OdometerLogDto, int> _f$odometerValue = Field(
    'odometerValue',
    _$odometerValue,
  );

  @override
  final MappableFields<OdometerLogDto> fields = const {
    #id: _f$id,
    #vehicleId: _f$vehicleId,
    #date: _f$date,
    #odometerValue: _f$odometerValue,
  };

  static OdometerLogDto _instantiate(DecodingData data) {
    return OdometerLogDto(
      id: data.dec(_f$id),
      vehicleId: data.dec(_f$vehicleId),
      date: data.dec(_f$date),
      odometerValue: data.dec(_f$odometerValue),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OdometerLogDto fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OdometerLogDto>(map);
  }

  static OdometerLogDto fromJson(String json) {
    return ensureInitialized().decodeJson<OdometerLogDto>(json);
  }
}

mixin OdometerLogDtoMappable {
  String toJson() {
    return OdometerLogDtoMapper.ensureInitialized().encodeJson<OdometerLogDto>(
      this as OdometerLogDto,
    );
  }

  Map<String, dynamic> toMap() {
    return OdometerLogDtoMapper.ensureInitialized().encodeMap<OdometerLogDto>(
      this as OdometerLogDto,
    );
  }

  OdometerLogDtoCopyWith<OdometerLogDto, OdometerLogDto, OdometerLogDto>
  get copyWith => _OdometerLogDtoCopyWithImpl<OdometerLogDto, OdometerLogDto>(
    this as OdometerLogDto,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return OdometerLogDtoMapper.ensureInitialized().stringifyValue(
      this as OdometerLogDto,
    );
  }

  @override
  bool operator ==(Object other) {
    return OdometerLogDtoMapper.ensureInitialized().equalsValue(
      this as OdometerLogDto,
      other,
    );
  }

  @override
  int get hashCode {
    return OdometerLogDtoMapper.ensureInitialized().hashValue(
      this as OdometerLogDto,
    );
  }
}

extension OdometerLogDtoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OdometerLogDto, $Out> {
  OdometerLogDtoCopyWith<$R, OdometerLogDto, $Out> get $asOdometerLogDto =>
      $base.as((v, t, t2) => _OdometerLogDtoCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OdometerLogDtoCopyWith<$R, $In extends OdometerLogDto, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? vehicleId, DateTime? date, int? odometerValue});
  OdometerLogDtoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _OdometerLogDtoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OdometerLogDto, $Out>
    implements OdometerLogDtoCopyWith<$R, OdometerLogDto, $Out> {
  _OdometerLogDtoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OdometerLogDto> $mapper =
      OdometerLogDtoMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? vehicleId,
    DateTime? date,
    int? odometerValue,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (vehicleId != null) #vehicleId: vehicleId,
      if (date != null) #date: date,
      if (odometerValue != null) #odometerValue: odometerValue,
    }),
  );
  @override
  OdometerLogDto $make(CopyWithData data) => OdometerLogDto(
    id: data.get(#id, or: $value.id),
    vehicleId: data.get(#vehicleId, or: $value.vehicleId),
    date: data.get(#date, or: $value.date),
    odometerValue: data.get(#odometerValue, or: $value.odometerValue),
  );

  @override
  OdometerLogDtoCopyWith<$R2, OdometerLogDto, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OdometerLogDtoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

