// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'maintenance_schedule_dto.dart';

class MaintenanceScheduleDtoMapper
    extends ClassMapperBase<MaintenanceScheduleDto> {
  MaintenanceScheduleDtoMapper._();

  static MaintenanceScheduleDtoMapper? _instance;
  static MaintenanceScheduleDtoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MaintenanceScheduleDtoMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'MaintenanceScheduleDto';

  static String _$id(MaintenanceScheduleDto v) => v.id;
  static const Field<MaintenanceScheduleDto, String> _f$id = Field('id', _$id);
  static String _$vehicleId(MaintenanceScheduleDto v) => v.vehicleId;
  static const Field<MaintenanceScheduleDto, String> _f$vehicleId = Field(
    'vehicleId',
    _$vehicleId,
  );
  static String _$scheduleType(MaintenanceScheduleDto v) => v.scheduleType;
  static const Field<MaintenanceScheduleDto, String> _f$scheduleType = Field(
    'scheduleType',
    _$scheduleType,
    opt: true,
    def: 'maintenance',
  );
  static String _$category(MaintenanceScheduleDto v) => v.category;
  static const Field<MaintenanceScheduleDto, String> _f$category = Field(
    'category',
    _$category,
  );
  static String _$note(MaintenanceScheduleDto v) => v.note;
  static const Field<MaintenanceScheduleDto, String> _f$note = Field(
    'note',
    _$note,
  );
  static DateTime? _$dueDate(MaintenanceScheduleDto v) => v.dueDate;
  static const Field<MaintenanceScheduleDto, DateTime> _f$dueDate = Field(
    'dueDate',
    _$dueDate,
  );
  static int? _$dueOdometer(MaintenanceScheduleDto v) => v.dueOdometer;
  static const Field<MaintenanceScheduleDto, int> _f$dueOdometer = Field(
    'dueOdometer',
    _$dueOdometer,
  );
  static int? _$recurrenceDays(MaintenanceScheduleDto v) => v.recurrenceDays;
  static const Field<MaintenanceScheduleDto, int> _f$recurrenceDays = Field(
    'recurrenceDays',
    _$recurrenceDays,
  );
  static int? _$recurrenceMonths(MaintenanceScheduleDto v) =>
      v.recurrenceMonths;
  static const Field<MaintenanceScheduleDto, int> _f$recurrenceMonths = Field(
    'recurrenceMonths',
    _$recurrenceMonths,
    opt: true,
  );
  static int? _$recurrenceOdometer(MaintenanceScheduleDto v) =>
      v.recurrenceOdometer;
  static const Field<MaintenanceScheduleDto, int> _f$recurrenceOdometer = Field(
    'recurrenceOdometer',
    _$recurrenceOdometer,
  );
  static bool _$isActive(MaintenanceScheduleDto v) => v.isActive;
  static const Field<MaintenanceScheduleDto, bool> _f$isActive = Field(
    'isActive',
    _$isActive,
  );
  static DateTime? _$completedAt(MaintenanceScheduleDto v) => v.completedAt;
  static const Field<MaintenanceScheduleDto, DateTime> _f$completedAt = Field(
    'completedAt',
    _$completedAt,
  );

  @override
  final MappableFields<MaintenanceScheduleDto> fields = const {
    #id: _f$id,
    #vehicleId: _f$vehicleId,
    #scheduleType: _f$scheduleType,
    #category: _f$category,
    #note: _f$note,
    #dueDate: _f$dueDate,
    #dueOdometer: _f$dueOdometer,
    #recurrenceDays: _f$recurrenceDays,
    #recurrenceMonths: _f$recurrenceMonths,
    #recurrenceOdometer: _f$recurrenceOdometer,
    #isActive: _f$isActive,
    #completedAt: _f$completedAt,
  };

  static MaintenanceScheduleDto _instantiate(DecodingData data) {
    return MaintenanceScheduleDto(
      id: data.dec(_f$id),
      vehicleId: data.dec(_f$vehicleId),
      scheduleType: data.dec(_f$scheduleType),
      category: data.dec(_f$category),
      note: data.dec(_f$note),
      dueDate: data.dec(_f$dueDate),
      dueOdometer: data.dec(_f$dueOdometer),
      recurrenceDays: data.dec(_f$recurrenceDays),
      recurrenceMonths: data.dec(_f$recurrenceMonths),
      recurrenceOdometer: data.dec(_f$recurrenceOdometer),
      isActive: data.dec(_f$isActive),
      completedAt: data.dec(_f$completedAt),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MaintenanceScheduleDto fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MaintenanceScheduleDto>(map);
  }

  static MaintenanceScheduleDto fromJson(String json) {
    return ensureInitialized().decodeJson<MaintenanceScheduleDto>(json);
  }
}

mixin MaintenanceScheduleDtoMappable {
  String toJson() {
    return MaintenanceScheduleDtoMapper.ensureInitialized()
        .encodeJson<MaintenanceScheduleDto>(this as MaintenanceScheduleDto);
  }

  Map<String, dynamic> toMap() {
    return MaintenanceScheduleDtoMapper.ensureInitialized()
        .encodeMap<MaintenanceScheduleDto>(this as MaintenanceScheduleDto);
  }

  MaintenanceScheduleDtoCopyWith<
    MaintenanceScheduleDto,
    MaintenanceScheduleDto,
    MaintenanceScheduleDto
  >
  get copyWith =>
      _MaintenanceScheduleDtoCopyWithImpl<
        MaintenanceScheduleDto,
        MaintenanceScheduleDto
      >(this as MaintenanceScheduleDto, $identity, $identity);
  @override
  String toString() {
    return MaintenanceScheduleDtoMapper.ensureInitialized().stringifyValue(
      this as MaintenanceScheduleDto,
    );
  }

  @override
  bool operator ==(Object other) {
    return MaintenanceScheduleDtoMapper.ensureInitialized().equalsValue(
      this as MaintenanceScheduleDto,
      other,
    );
  }

  @override
  int get hashCode {
    return MaintenanceScheduleDtoMapper.ensureInitialized().hashValue(
      this as MaintenanceScheduleDto,
    );
  }
}

extension MaintenanceScheduleDtoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MaintenanceScheduleDto, $Out> {
  MaintenanceScheduleDtoCopyWith<$R, MaintenanceScheduleDto, $Out>
  get $asMaintenanceScheduleDto => $base.as(
    (v, t, t2) => _MaintenanceScheduleDtoCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class MaintenanceScheduleDtoCopyWith<
  $R,
  $In extends MaintenanceScheduleDto,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? vehicleId,
    String? scheduleType,
    String? category,
    String? note,
    DateTime? dueDate,
    int? dueOdometer,
    int? recurrenceDays,
    int? recurrenceMonths,
    int? recurrenceOdometer,
    bool? isActive,
    DateTime? completedAt,
  });
  MaintenanceScheduleDtoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MaintenanceScheduleDtoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MaintenanceScheduleDto, $Out>
    implements
        MaintenanceScheduleDtoCopyWith<$R, MaintenanceScheduleDto, $Out> {
  _MaintenanceScheduleDtoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MaintenanceScheduleDto> $mapper =
      MaintenanceScheduleDtoMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? vehicleId,
    String? scheduleType,
    String? category,
    String? note,
    Object? dueDate = $none,
    Object? dueOdometer = $none,
    Object? recurrenceDays = $none,
    Object? recurrenceMonths = $none,
    Object? recurrenceOdometer = $none,
    bool? isActive,
    Object? completedAt = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (vehicleId != null) #vehicleId: vehicleId,
      if (scheduleType != null) #scheduleType: scheduleType,
      if (category != null) #category: category,
      if (note != null) #note: note,
      if (dueDate != $none) #dueDate: dueDate,
      if (dueOdometer != $none) #dueOdometer: dueOdometer,
      if (recurrenceDays != $none) #recurrenceDays: recurrenceDays,
      if (recurrenceMonths != $none) #recurrenceMonths: recurrenceMonths,
      if (recurrenceOdometer != $none) #recurrenceOdometer: recurrenceOdometer,
      if (isActive != null) #isActive: isActive,
      if (completedAt != $none) #completedAt: completedAt,
    }),
  );
  @override
  MaintenanceScheduleDto $make(CopyWithData data) => MaintenanceScheduleDto(
    id: data.get(#id, or: $value.id),
    vehicleId: data.get(#vehicleId, or: $value.vehicleId),
    scheduleType: data.get(#scheduleType, or: $value.scheduleType),
    category: data.get(#category, or: $value.category),
    note: data.get(#note, or: $value.note),
    dueDate: data.get(#dueDate, or: $value.dueDate),
    dueOdometer: data.get(#dueOdometer, or: $value.dueOdometer),
    recurrenceDays: data.get(#recurrenceDays, or: $value.recurrenceDays),
    recurrenceMonths: data.get(#recurrenceMonths, or: $value.recurrenceMonths),
    recurrenceOdometer: data.get(
      #recurrenceOdometer,
      or: $value.recurrenceOdometer,
    ),
    isActive: data.get(#isActive, or: $value.isActive),
    completedAt: data.get(#completedAt, or: $value.completedAt),
  );

  @override
  MaintenanceScheduleDtoCopyWith<$R2, MaintenanceScheduleDto, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _MaintenanceScheduleDtoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

