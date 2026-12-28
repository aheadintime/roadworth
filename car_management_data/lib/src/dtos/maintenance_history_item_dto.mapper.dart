// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'maintenance_history_item_dto.dart';

class MaintenanceHistoryItemDtoMapper
    extends ClassMapperBase<MaintenanceHistoryItemDto> {
  MaintenanceHistoryItemDtoMapper._();

  static MaintenanceHistoryItemDtoMapper? _instance;
  static MaintenanceHistoryItemDtoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = MaintenanceHistoryItemDtoMapper._(),
      );
    }
    return _instance!;
  }

  @override
  final String id = 'MaintenanceHistoryItemDto';

  static String _$id(MaintenanceHistoryItemDto v) => v.id;
  static const Field<MaintenanceHistoryItemDto, String> _f$id = Field(
    'id',
    _$id,
  );
  static String _$vehicleId(MaintenanceHistoryItemDto v) => v.vehicleId;
  static const Field<MaintenanceHistoryItemDto, String> _f$vehicleId = Field(
    'vehicleId',
    _$vehicleId,
  );
  static DateTime _$date(MaintenanceHistoryItemDto v) => v.date;
  static const Field<MaintenanceHistoryItemDto, DateTime> _f$date = Field(
    'date',
    _$date,
  );
  static String _$note(MaintenanceHistoryItemDto v) => v.note;
  static const Field<MaintenanceHistoryItemDto, String> _f$note = Field(
    'note',
    _$note,
  );
  static String _$category(MaintenanceHistoryItemDto v) => v.category;
  static const Field<MaintenanceHistoryItemDto, String> _f$category = Field(
    'category',
    _$category,
  );
  static double _$cost(MaintenanceHistoryItemDto v) => v.cost;
  static const Field<MaintenanceHistoryItemDto, double> _f$cost = Field(
    'cost',
    _$cost,
  );
  static String _$currency(MaintenanceHistoryItemDto v) => v.currency;
  static const Field<MaintenanceHistoryItemDto, String> _f$currency = Field(
    'currency',
    _$currency,
  );
  static List<String> _$attachmentReferences(MaintenanceHistoryItemDto v) =>
      v.attachmentReferences;
  static const Field<MaintenanceHistoryItemDto, List<String>>
  _f$attachmentReferences = Field(
    'attachmentReferences',
    _$attachmentReferences,
    opt: true,
    def: const [],
  );

  @override
  final MappableFields<MaintenanceHistoryItemDto> fields = const {
    #id: _f$id,
    #vehicleId: _f$vehicleId,
    #date: _f$date,
    #note: _f$note,
    #category: _f$category,
    #cost: _f$cost,
    #currency: _f$currency,
    #attachmentReferences: _f$attachmentReferences,
  };

  static MaintenanceHistoryItemDto _instantiate(DecodingData data) {
    return MaintenanceHistoryItemDto(
      id: data.dec(_f$id),
      vehicleId: data.dec(_f$vehicleId),
      date: data.dec(_f$date),
      note: data.dec(_f$note),
      category: data.dec(_f$category),
      cost: data.dec(_f$cost),
      currency: data.dec(_f$currency),
      attachmentReferences: data.dec(_f$attachmentReferences),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MaintenanceHistoryItemDto fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MaintenanceHistoryItemDto>(map);
  }

  static MaintenanceHistoryItemDto fromJson(String json) {
    return ensureInitialized().decodeJson<MaintenanceHistoryItemDto>(json);
  }
}

mixin MaintenanceHistoryItemDtoMappable {
  String toJson() {
    return MaintenanceHistoryItemDtoMapper.ensureInitialized()
        .encodeJson<MaintenanceHistoryItemDto>(
          this as MaintenanceHistoryItemDto,
        );
  }

  Map<String, dynamic> toMap() {
    return MaintenanceHistoryItemDtoMapper.ensureInitialized()
        .encodeMap<MaintenanceHistoryItemDto>(
          this as MaintenanceHistoryItemDto,
        );
  }

  MaintenanceHistoryItemDtoCopyWith<
    MaintenanceHistoryItemDto,
    MaintenanceHistoryItemDto,
    MaintenanceHistoryItemDto
  >
  get copyWith =>
      _MaintenanceHistoryItemDtoCopyWithImpl<
        MaintenanceHistoryItemDto,
        MaintenanceHistoryItemDto
      >(this as MaintenanceHistoryItemDto, $identity, $identity);
  @override
  String toString() {
    return MaintenanceHistoryItemDtoMapper.ensureInitialized().stringifyValue(
      this as MaintenanceHistoryItemDto,
    );
  }

  @override
  bool operator ==(Object other) {
    return MaintenanceHistoryItemDtoMapper.ensureInitialized().equalsValue(
      this as MaintenanceHistoryItemDto,
      other,
    );
  }

  @override
  int get hashCode {
    return MaintenanceHistoryItemDtoMapper.ensureInitialized().hashValue(
      this as MaintenanceHistoryItemDto,
    );
  }
}

extension MaintenanceHistoryItemDtoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MaintenanceHistoryItemDto, $Out> {
  MaintenanceHistoryItemDtoCopyWith<$R, MaintenanceHistoryItemDto, $Out>
  get $asMaintenanceHistoryItemDto => $base.as(
    (v, t, t2) => _MaintenanceHistoryItemDtoCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class MaintenanceHistoryItemDtoCopyWith<
  $R,
  $In extends MaintenanceHistoryItemDto,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get attachmentReferences;
  $R call({
    String? id,
    String? vehicleId,
    DateTime? date,
    String? note,
    String? category,
    double? cost,
    String? currency,
    List<String>? attachmentReferences,
  });
  MaintenanceHistoryItemDtoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MaintenanceHistoryItemDtoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MaintenanceHistoryItemDto, $Out>
    implements
        MaintenanceHistoryItemDtoCopyWith<$R, MaintenanceHistoryItemDto, $Out> {
  _MaintenanceHistoryItemDtoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MaintenanceHistoryItemDto> $mapper =
      MaintenanceHistoryItemDtoMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get attachmentReferences => ListCopyWith(
    $value.attachmentReferences,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(attachmentReferences: v),
  );
  @override
  $R call({
    String? id,
    String? vehicleId,
    DateTime? date,
    String? note,
    String? category,
    double? cost,
    String? currency,
    List<String>? attachmentReferences,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (vehicleId != null) #vehicleId: vehicleId,
      if (date != null) #date: date,
      if (note != null) #note: note,
      if (category != null) #category: category,
      if (cost != null) #cost: cost,
      if (currency != null) #currency: currency,
      if (attachmentReferences != null)
        #attachmentReferences: attachmentReferences,
    }),
  );
  @override
  MaintenanceHistoryItemDto $make(CopyWithData data) =>
      MaintenanceHistoryItemDto(
        id: data.get(#id, or: $value.id),
        vehicleId: data.get(#vehicleId, or: $value.vehicleId),
        date: data.get(#date, or: $value.date),
        note: data.get(#note, or: $value.note),
        category: data.get(#category, or: $value.category),
        cost: data.get(#cost, or: $value.cost),
        currency: data.get(#currency, or: $value.currency),
        attachmentReferences: data.get(
          #attachmentReferences,
          or: $value.attachmentReferences,
        ),
      );

  @override
  MaintenanceHistoryItemDtoCopyWith<$R2, MaintenanceHistoryItemDto, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _MaintenanceHistoryItemDtoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

