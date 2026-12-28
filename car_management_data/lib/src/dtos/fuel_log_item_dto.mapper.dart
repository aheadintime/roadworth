// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'fuel_log_item_dto.dart';

class FuelLogItemDtoMapper extends ClassMapperBase<FuelLogItemDto> {
  FuelLogItemDtoMapper._();

  static FuelLogItemDtoMapper? _instance;
  static FuelLogItemDtoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FuelLogItemDtoMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'FuelLogItemDto';

  static String _$id(FuelLogItemDto v) => v.id;
  static const Field<FuelLogItemDto, String> _f$id = Field('id', _$id);
  static String _$vehicleId(FuelLogItemDto v) => v.vehicleId;
  static const Field<FuelLogItemDto, String> _f$vehicleId = Field(
    'vehicleId',
    _$vehicleId,
  );
  static DateTime _$date(FuelLogItemDto v) => v.date;
  static const Field<FuelLogItemDto, DateTime> _f$date = Field('date', _$date);
  static int _$currentOdometerValue(FuelLogItemDto v) => v.currentOdometerValue;
  static const Field<FuelLogItemDto, int> _f$currentOdometerValue = Field(
    'currentOdometerValue',
    _$currentOdometerValue,
  );
  static double _$amountOfLitres(FuelLogItemDto v) => v.amountOfLitres;
  static const Field<FuelLogItemDto, double> _f$amountOfLitres = Field(
    'amountOfLitres',
    _$amountOfLitres,
  );
  static double _$totalCost(FuelLogItemDto v) => v.totalCost;
  static const Field<FuelLogItemDto, double> _f$totalCost = Field(
    'totalCost',
    _$totalCost,
  );
  static String _$currency(FuelLogItemDto v) => v.currency;
  static const Field<FuelLogItemDto, String> _f$currency = Field(
    'currency',
    _$currency,
  );

  @override
  final MappableFields<FuelLogItemDto> fields = const {
    #id: _f$id,
    #vehicleId: _f$vehicleId,
    #date: _f$date,
    #currentOdometerValue: _f$currentOdometerValue,
    #amountOfLitres: _f$amountOfLitres,
    #totalCost: _f$totalCost,
    #currency: _f$currency,
  };

  static FuelLogItemDto _instantiate(DecodingData data) {
    return FuelLogItemDto(
      id: data.dec(_f$id),
      vehicleId: data.dec(_f$vehicleId),
      date: data.dec(_f$date),
      currentOdometerValue: data.dec(_f$currentOdometerValue),
      amountOfLitres: data.dec(_f$amountOfLitres),
      totalCost: data.dec(_f$totalCost),
      currency: data.dec(_f$currency),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static FuelLogItemDto fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FuelLogItemDto>(map);
  }

  static FuelLogItemDto fromJson(String json) {
    return ensureInitialized().decodeJson<FuelLogItemDto>(json);
  }
}

mixin FuelLogItemDtoMappable {
  String toJson() {
    return FuelLogItemDtoMapper.ensureInitialized().encodeJson<FuelLogItemDto>(
      this as FuelLogItemDto,
    );
  }

  Map<String, dynamic> toMap() {
    return FuelLogItemDtoMapper.ensureInitialized().encodeMap<FuelLogItemDto>(
      this as FuelLogItemDto,
    );
  }

  FuelLogItemDtoCopyWith<FuelLogItemDto, FuelLogItemDto, FuelLogItemDto>
  get copyWith => _FuelLogItemDtoCopyWithImpl<FuelLogItemDto, FuelLogItemDto>(
    this as FuelLogItemDto,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return FuelLogItemDtoMapper.ensureInitialized().stringifyValue(
      this as FuelLogItemDto,
    );
  }

  @override
  bool operator ==(Object other) {
    return FuelLogItemDtoMapper.ensureInitialized().equalsValue(
      this as FuelLogItemDto,
      other,
    );
  }

  @override
  int get hashCode {
    return FuelLogItemDtoMapper.ensureInitialized().hashValue(
      this as FuelLogItemDto,
    );
  }
}

extension FuelLogItemDtoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FuelLogItemDto, $Out> {
  FuelLogItemDtoCopyWith<$R, FuelLogItemDto, $Out> get $asFuelLogItemDto =>
      $base.as((v, t, t2) => _FuelLogItemDtoCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class FuelLogItemDtoCopyWith<$R, $In extends FuelLogItemDto, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? vehicleId,
    DateTime? date,
    int? currentOdometerValue,
    double? amountOfLitres,
    double? totalCost,
    String? currency,
  });
  FuelLogItemDtoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _FuelLogItemDtoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FuelLogItemDto, $Out>
    implements FuelLogItemDtoCopyWith<$R, FuelLogItemDto, $Out> {
  _FuelLogItemDtoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FuelLogItemDto> $mapper =
      FuelLogItemDtoMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? vehicleId,
    DateTime? date,
    int? currentOdometerValue,
    double? amountOfLitres,
    double? totalCost,
    String? currency,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (vehicleId != null) #vehicleId: vehicleId,
      if (date != null) #date: date,
      if (currentOdometerValue != null)
        #currentOdometerValue: currentOdometerValue,
      if (amountOfLitres != null) #amountOfLitres: amountOfLitres,
      if (totalCost != null) #totalCost: totalCost,
      if (currency != null) #currency: currency,
    }),
  );
  @override
  FuelLogItemDto $make(CopyWithData data) => FuelLogItemDto(
    id: data.get(#id, or: $value.id),
    vehicleId: data.get(#vehicleId, or: $value.vehicleId),
    date: data.get(#date, or: $value.date),
    currentOdometerValue: data.get(
      #currentOdometerValue,
      or: $value.currentOdometerValue,
    ),
    amountOfLitres: data.get(#amountOfLitres, or: $value.amountOfLitres),
    totalCost: data.get(#totalCost, or: $value.totalCost),
    currency: data.get(#currency, or: $value.currency),
  );

  @override
  FuelLogItemDtoCopyWith<$R2, FuelLogItemDto, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _FuelLogItemDtoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

