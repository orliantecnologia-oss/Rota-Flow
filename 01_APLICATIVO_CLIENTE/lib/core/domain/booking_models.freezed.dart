// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PassengerAccount {

 String get id; String get tenantId; String get fullName; String get cpf; String get email; String get phone; String? get birthDate; DateTime get consentAt;
/// Create a copy of PassengerAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassengerAccountCopyWith<PassengerAccount> get copyWith => _$PassengerAccountCopyWithImpl<PassengerAccount>(this as PassengerAccount, _$identity);

  /// Serializes this PassengerAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PassengerAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassengerAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.cpf, _this.cpf) || other.cpf == _this.cpf)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.consentAt, _this.consentAt) || other.consentAt == _this.consentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PassengerAccount;
  return Object.hash(runtimeType,_this.id,_this.tenantId,_this.fullName,_this.cpf,_this.email,_this.phone,_this.birthDate,_this.consentAt);
}

@override
String toString() {
  final _this = this as PassengerAccount;
  return 'PassengerAccount(id: ${_this.id}, tenantId: ${_this.tenantId}, fullName: ${_this.fullName}, cpf: ${_this.cpf}, email: ${_this.email}, phone: ${_this.phone}, birthDate: ${_this.birthDate}, consentAt: ${_this.consentAt})';
}


}

/// @nodoc
abstract mixin class $PassengerAccountCopyWith<$Res>  {
  factory $PassengerAccountCopyWith(PassengerAccount value, $Res Function(PassengerAccount) _then) = _$PassengerAccountCopyWithImpl;
@useResult
$Res call({
 String id, String tenantId, String fullName, String cpf, String email, String phone, String? birthDate, DateTime consentAt
});




}
/// @nodoc
class _$PassengerAccountCopyWithImpl<$Res>
    implements $PassengerAccountCopyWith<$Res> {
  _$PassengerAccountCopyWithImpl(this._self, this._then);

  final PassengerAccount _self;
  final $Res Function(PassengerAccount) _then;

/// Create a copy of PassengerAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? fullName = null,Object? cpf = null,Object? email = null,Object? phone = null,Object? birthDate = freezed,Object? consentAt = null,}) {
  return _then(PassengerAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,cpf: null == cpf ? _self.cpf : cpf // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,consentAt: null == consentAt ? _self.consentAt : consentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PassengerAccount].
extension PassengerAccountPatterns on PassengerAccount {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassengerAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassengerAccount() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassengerAccount value)  $default,){
final _that = this;
switch (_that) {
case _PassengerAccount():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassengerAccount value)?  $default,){
final _that = this;
switch (_that) {
case _PassengerAccount() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tenantId,  String fullName,  String cpf,  String email,  String phone,  String? birthDate,  DateTime consentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassengerAccount() when $default != null:
return $default(_that.id,_that.tenantId,_that.fullName,_that.cpf,_that.email,_that.phone,_that.birthDate,_that.consentAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tenantId,  String fullName,  String cpf,  String email,  String phone,  String? birthDate,  DateTime consentAt)  $default,) {final _that = this;
switch (_that) {
case _PassengerAccount():
return $default(_that.id,_that.tenantId,_that.fullName,_that.cpf,_that.email,_that.phone,_that.birthDate,_that.consentAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tenantId,  String fullName,  String cpf,  String email,  String phone,  String? birthDate,  DateTime consentAt)?  $default,) {final _that = this;
switch (_that) {
case _PassengerAccount() when $default != null:
return $default(_that.id,_that.tenantId,_that.fullName,_that.cpf,_that.email,_that.phone,_that.birthDate,_that.consentAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PassengerAccount implements PassengerAccount {
  const _PassengerAccount({required this.id, required this.tenantId, required this.fullName, required this.cpf, required this.email, required this.phone, this.birthDate, required this.consentAt});
  factory _PassengerAccount.fromJson(Map<String, dynamic> json) => _$PassengerAccountFromJson(json);

@override final  String id;
@override final  String tenantId;
@override final  String fullName;
@override final  String cpf;
@override final  String email;
@override final  String phone;
@override final  String? birthDate;
@override final  DateTime consentAt;

/// Create a copy of PassengerAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassengerAccountCopyWith<_PassengerAccount> get copyWith => __$PassengerAccountCopyWithImpl<_PassengerAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PassengerAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassengerAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.cpf, cpf) || other.cpf == cpf)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.consentAt, consentAt) || other.consentAt == consentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tenantId,fullName,cpf,email,phone,birthDate,consentAt);
}

@override
String toString() {
    return 'PassengerAccount(id: $id, tenantId: $tenantId, fullName: $fullName, cpf: $cpf, email: $email, phone: $phone, birthDate: $birthDate, consentAt: $consentAt)';
}


}

/// @nodoc
abstract mixin class _$PassengerAccountCopyWith<$Res> implements $PassengerAccountCopyWith<$Res> {
  factory _$PassengerAccountCopyWith(_PassengerAccount value, $Res Function(_PassengerAccount) _then) = __$PassengerAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String tenantId, String fullName, String cpf, String email, String phone, String? birthDate, DateTime consentAt
});




}
/// @nodoc
class __$PassengerAccountCopyWithImpl<$Res>
    implements _$PassengerAccountCopyWith<$Res> {
  __$PassengerAccountCopyWithImpl(this._self, this._then);

  final _PassengerAccount _self;
  final $Res Function(_PassengerAccount) _then;

/// Create a copy of PassengerAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? fullName = null,Object? cpf = null,Object? email = null,Object? phone = null,Object? birthDate = freezed,Object? consentAt = null,}) {
  return _then(_PassengerAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,cpf: null == cpf ? _self.cpf : cpf // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,consentAt: null == consentAt ? _self.consentAt : consentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TripStop {

 String get id; String get stopName; String get city; String get state; String get address; String? get instructions; int get position; DateTime get scheduledAt; bool get allowsBoarding; bool get allowsAlighting;
/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripStopCopyWith<TripStop> get copyWith => _$TripStopCopyWithImpl<TripStop>(this as TripStop, _$identity);

  /// Serializes this TripStop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripStop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripStop&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.stopName, _this.stopName) || other.stopName == _this.stopName)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.allowsBoarding, _this.allowsBoarding) || other.allowsBoarding == _this.allowsBoarding)&&(identical(other.allowsAlighting, _this.allowsAlighting) || other.allowsAlighting == _this.allowsAlighting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripStop;
  return Object.hash(runtimeType,_this.id,_this.stopName,_this.city,_this.state,_this.address,_this.instructions,_this.position,_this.scheduledAt,_this.allowsBoarding,_this.allowsAlighting);
}

@override
String toString() {
  final _this = this as TripStop;
  return 'TripStop(id: ${_this.id}, stopName: ${_this.stopName}, city: ${_this.city}, state: ${_this.state}, address: ${_this.address}, instructions: ${_this.instructions}, position: ${_this.position}, scheduledAt: ${_this.scheduledAt}, allowsBoarding: ${_this.allowsBoarding}, allowsAlighting: ${_this.allowsAlighting})';
}


}

/// @nodoc
abstract mixin class $TripStopCopyWith<$Res>  {
  factory $TripStopCopyWith(TripStop value, $Res Function(TripStop) _then) = _$TripStopCopyWithImpl;
@useResult
$Res call({
 String id, String stopName, String city, String state, String address, String? instructions, int position, DateTime scheduledAt, bool allowsBoarding, bool allowsAlighting
});




}
/// @nodoc
class _$TripStopCopyWithImpl<$Res>
    implements $TripStopCopyWith<$Res> {
  _$TripStopCopyWithImpl(this._self, this._then);

  final TripStop _self;
  final $Res Function(TripStop) _then;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stopName = null,Object? city = null,Object? state = null,Object? address = null,Object? instructions = freezed,Object? position = null,Object? scheduledAt = null,Object? allowsBoarding = null,Object? allowsAlighting = null,}) {
  return _then(TripStop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stopName: null == stopName ? _self.stopName : stopName // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,allowsBoarding: null == allowsBoarding ? _self.allowsBoarding : allowsBoarding // ignore: cast_nullable_to_non_nullable
as bool,allowsAlighting: null == allowsAlighting ? _self.allowsAlighting : allowsAlighting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TripStop].
extension TripStopPatterns on TripStop {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripStop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripStop value)  $default,){
final _that = this;
switch (_that) {
case _TripStop():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripStop value)?  $default,){
final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String stopName,  String city,  String state,  String address,  String? instructions,  int position,  DateTime scheduledAt,  bool allowsBoarding,  bool allowsAlighting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that.id,_that.stopName,_that.city,_that.state,_that.address,_that.instructions,_that.position,_that.scheduledAt,_that.allowsBoarding,_that.allowsAlighting);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String stopName,  String city,  String state,  String address,  String? instructions,  int position,  DateTime scheduledAt,  bool allowsBoarding,  bool allowsAlighting)  $default,) {final _that = this;
switch (_that) {
case _TripStop():
return $default(_that.id,_that.stopName,_that.city,_that.state,_that.address,_that.instructions,_that.position,_that.scheduledAt,_that.allowsBoarding,_that.allowsAlighting);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String stopName,  String city,  String state,  String address,  String? instructions,  int position,  DateTime scheduledAt,  bool allowsBoarding,  bool allowsAlighting)?  $default,) {final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that.id,_that.stopName,_that.city,_that.state,_that.address,_that.instructions,_that.position,_that.scheduledAt,_that.allowsBoarding,_that.allowsAlighting);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripStop implements TripStop {
  const _TripStop({required this.id, required this.stopName, required this.city, required this.state, required this.address, this.instructions, required this.position, required this.scheduledAt, required this.allowsBoarding, required this.allowsAlighting});
  factory _TripStop.fromJson(Map<String, dynamic> json) => _$TripStopFromJson(json);

@override final  String id;
@override final  String stopName;
@override final  String city;
@override final  String state;
@override final  String address;
@override final  String? instructions;
@override final  int position;
@override final  DateTime scheduledAt;
@override final  bool allowsBoarding;
@override final  bool allowsAlighting;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripStopCopyWith<_TripStop> get copyWith => __$TripStopCopyWithImpl<_TripStop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripStopToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripStop&&(identical(other.id, id) || other.id == id)&&(identical(other.stopName, stopName) || other.stopName == stopName)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.address, address) || other.address == address)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.position, position) || other.position == position)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.allowsBoarding, allowsBoarding) || other.allowsBoarding == allowsBoarding)&&(identical(other.allowsAlighting, allowsAlighting) || other.allowsAlighting == allowsAlighting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,stopName,city,state,address,instructions,position,scheduledAt,allowsBoarding,allowsAlighting);
}

@override
String toString() {
    return 'TripStop(id: $id, stopName: $stopName, city: $city, state: $state, address: $address, instructions: $instructions, position: $position, scheduledAt: $scheduledAt, allowsBoarding: $allowsBoarding, allowsAlighting: $allowsAlighting)';
}


}

/// @nodoc
abstract mixin class _$TripStopCopyWith<$Res> implements $TripStopCopyWith<$Res> {
  factory _$TripStopCopyWith(_TripStop value, $Res Function(_TripStop) _then) = __$TripStopCopyWithImpl;
@override @useResult
$Res call({
 String id, String stopName, String city, String state, String address, String? instructions, int position, DateTime scheduledAt, bool allowsBoarding, bool allowsAlighting
});




}
/// @nodoc
class __$TripStopCopyWithImpl<$Res>
    implements _$TripStopCopyWith<$Res> {
  __$TripStopCopyWithImpl(this._self, this._then);

  final _TripStop _self;
  final $Res Function(_TripStop) _then;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stopName = null,Object? city = null,Object? state = null,Object? address = null,Object? instructions = freezed,Object? position = null,Object? scheduledAt = null,Object? allowsBoarding = null,Object? allowsAlighting = null,}) {
  return _then(_TripStop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stopName: null == stopName ? _self.stopName : stopName // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,allowsBoarding: null == allowsBoarding ? _self.allowsBoarding : allowsBoarding // ignore: cast_nullable_to_non_nullable
as bool,allowsAlighting: null == allowsAlighting ? _self.allowsAlighting : allowsAlighting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TripSummary {

 String get id; String get tenantId; String get routeName; String get originCity; String get originState; String get destinationCity; String get destinationState; DateTime get departsAt; DateTime get arrivesAt; int get durationMinutes; VehicleType get vehicleType; String get categoryLabel; String get vehicleModel; List<String> get amenities; String get baggageAllowance; int get basePriceCents; int get availableSeatsCount; int get totalSeatsCount; TripStatus get status; bool get isBestOption;
/// Create a copy of TripSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripSummaryCopyWith<TripSummary> get copyWith => _$TripSummaryCopyWithImpl<TripSummary>(this as TripSummary, _$identity);

  /// Serializes this TripSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.routeName, _this.routeName) || other.routeName == _this.routeName)&&(identical(other.originCity, _this.originCity) || other.originCity == _this.originCity)&&(identical(other.originState, _this.originState) || other.originState == _this.originState)&&(identical(other.destinationCity, _this.destinationCity) || other.destinationCity == _this.destinationCity)&&(identical(other.destinationState, _this.destinationState) || other.destinationState == _this.destinationState)&&(identical(other.departsAt, _this.departsAt) || other.departsAt == _this.departsAt)&&(identical(other.arrivesAt, _this.arrivesAt) || other.arrivesAt == _this.arrivesAt)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.vehicleType, _this.vehicleType) || other.vehicleType == _this.vehicleType)&&(identical(other.categoryLabel, _this.categoryLabel) || other.categoryLabel == _this.categoryLabel)&&(identical(other.vehicleModel, _this.vehicleModel) || other.vehicleModel == _this.vehicleModel)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&(identical(other.baggageAllowance, _this.baggageAllowance) || other.baggageAllowance == _this.baggageAllowance)&&(identical(other.basePriceCents, _this.basePriceCents) || other.basePriceCents == _this.basePriceCents)&&(identical(other.availableSeatsCount, _this.availableSeatsCount) || other.availableSeatsCount == _this.availableSeatsCount)&&(identical(other.totalSeatsCount, _this.totalSeatsCount) || other.totalSeatsCount == _this.totalSeatsCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isBestOption, _this.isBestOption) || other.isBestOption == _this.isBestOption));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripSummary;
  return Object.hashAll([runtimeType,_this.id,_this.tenantId,_this.routeName,_this.originCity,_this.originState,_this.destinationCity,_this.destinationState,_this.departsAt,_this.arrivesAt,_this.durationMinutes,_this.vehicleType,_this.categoryLabel,_this.vehicleModel,const DeepCollectionEquality().hash(_this.amenities),_this.baggageAllowance,_this.basePriceCents,_this.availableSeatsCount,_this.totalSeatsCount,_this.status,_this.isBestOption]);
}

@override
String toString() {
  final _this = this as TripSummary;
  return 'TripSummary(id: ${_this.id}, tenantId: ${_this.tenantId}, routeName: ${_this.routeName}, originCity: ${_this.originCity}, originState: ${_this.originState}, destinationCity: ${_this.destinationCity}, destinationState: ${_this.destinationState}, departsAt: ${_this.departsAt}, arrivesAt: ${_this.arrivesAt}, durationMinutes: ${_this.durationMinutes}, vehicleType: ${_this.vehicleType}, categoryLabel: ${_this.categoryLabel}, vehicleModel: ${_this.vehicleModel}, amenities: ${_this.amenities}, baggageAllowance: ${_this.baggageAllowance}, basePriceCents: ${_this.basePriceCents}, availableSeatsCount: ${_this.availableSeatsCount}, totalSeatsCount: ${_this.totalSeatsCount}, status: ${_this.status}, isBestOption: ${_this.isBestOption})';
}


}

/// @nodoc
abstract mixin class $TripSummaryCopyWith<$Res>  {
  factory $TripSummaryCopyWith(TripSummary value, $Res Function(TripSummary) _then) = _$TripSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String tenantId, String routeName, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, int durationMinutes, VehicleType vehicleType, String categoryLabel, String vehicleModel, List<String> amenities, String baggageAllowance, int basePriceCents, int availableSeatsCount, int totalSeatsCount, TripStatus status, bool isBestOption
});




}
/// @nodoc
class _$TripSummaryCopyWithImpl<$Res>
    implements $TripSummaryCopyWith<$Res> {
  _$TripSummaryCopyWithImpl(this._self, this._then);

  final TripSummary _self;
  final $Res Function(TripSummary) _then;

/// Create a copy of TripSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? routeName = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? durationMinutes = null,Object? vehicleType = null,Object? categoryLabel = null,Object? vehicleModel = null,Object? amenities = null,Object? baggageAllowance = null,Object? basePriceCents = null,Object? availableSeatsCount = null,Object? totalSeatsCount = null,Object? status = null,Object? isBestOption = null,}) {
  return _then(TripSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,routeName: null == routeName ? _self.routeName : routeName // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,baggageAllowance: null == baggageAllowance ? _self.baggageAllowance : baggageAllowance // ignore: cast_nullable_to_non_nullable
as String,basePriceCents: null == basePriceCents ? _self.basePriceCents : basePriceCents // ignore: cast_nullable_to_non_nullable
as int,availableSeatsCount: null == availableSeatsCount ? _self.availableSeatsCount : availableSeatsCount // ignore: cast_nullable_to_non_nullable
as int,totalSeatsCount: null == totalSeatsCount ? _self.totalSeatsCount : totalSeatsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,isBestOption: null == isBestOption ? _self.isBestOption : isBestOption // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TripSummary].
extension TripSummaryPatterns on TripSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripSummary value)  $default,){
final _that = this;
switch (_that) {
case _TripSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TripSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripSummary() when $default != null:
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption)  $default,) {final _that = this;
switch (_that) {
case _TripSummary():
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption)?  $default,) {final _that = this;
switch (_that) {
case _TripSummary() when $default != null:
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripSummary implements TripSummary {
  const _TripSummary({required this.id, required this.tenantId, required this.routeName, required this.originCity, required this.originState, required this.destinationCity, required this.destinationState, required this.departsAt, required this.arrivesAt, required this.durationMinutes, required this.vehicleType, required this.categoryLabel, required this.vehicleModel, required  List<String> amenities, required this.baggageAllowance, required this.basePriceCents, required this.availableSeatsCount, required this.totalSeatsCount, required this.status, this.isBestOption = false}): _amenities = amenities;
  factory _TripSummary.fromJson(Map<String, dynamic> json) => _$TripSummaryFromJson(json);

@override final  String id;
@override final  String tenantId;
@override final  String routeName;
@override final  String originCity;
@override final  String originState;
@override final  String destinationCity;
@override final  String destinationState;
@override final  DateTime departsAt;
@override final  DateTime arrivesAt;
@override final  int durationMinutes;
@override final  VehicleType vehicleType;
@override final  String categoryLabel;
@override final  String vehicleModel;
 final  List<String> _amenities;
@override List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

@override final  String baggageAllowance;
@override final  int basePriceCents;
@override final  int availableSeatsCount;
@override final  int totalSeatsCount;
@override final  TripStatus status;
@override@JsonKey() final  bool isBestOption;

/// Create a copy of TripSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripSummaryCopyWith<_TripSummary> get copyWith => __$TripSummaryCopyWithImpl<_TripSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.routeName, routeName) || other.routeName == routeName)&&(identical(other.originCity, originCity) || other.originCity == originCity)&&(identical(other.originState, originState) || other.originState == originState)&&(identical(other.destinationCity, destinationCity) || other.destinationCity == destinationCity)&&(identical(other.destinationState, destinationState) || other.destinationState == destinationState)&&(identical(other.departsAt, departsAt) || other.departsAt == departsAt)&&(identical(other.arrivesAt, arrivesAt) || other.arrivesAt == arrivesAt)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.vehicleType, vehicleType) || other.vehicleType == vehicleType)&&(identical(other.categoryLabel, categoryLabel) || other.categoryLabel == categoryLabel)&&(identical(other.vehicleModel, vehicleModel) || other.vehicleModel == vehicleModel)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&(identical(other.baggageAllowance, baggageAllowance) || other.baggageAllowance == baggageAllowance)&&(identical(other.basePriceCents, basePriceCents) || other.basePriceCents == basePriceCents)&&(identical(other.availableSeatsCount, availableSeatsCount) || other.availableSeatsCount == availableSeatsCount)&&(identical(other.totalSeatsCount, totalSeatsCount) || other.totalSeatsCount == totalSeatsCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.isBestOption, isBestOption) || other.isBestOption == isBestOption));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,tenantId,routeName,originCity,originState,destinationCity,destinationState,departsAt,arrivesAt,durationMinutes,vehicleType,categoryLabel,vehicleModel,const DeepCollectionEquality().hash(_amenities),baggageAllowance,basePriceCents,availableSeatsCount,totalSeatsCount,status,isBestOption]);
}

@override
String toString() {
    return 'TripSummary(id: $id, tenantId: $tenantId, routeName: $routeName, originCity: $originCity, originState: $originState, destinationCity: $destinationCity, destinationState: $destinationState, departsAt: $departsAt, arrivesAt: $arrivesAt, durationMinutes: $durationMinutes, vehicleType: $vehicleType, categoryLabel: $categoryLabel, vehicleModel: $vehicleModel, amenities: $amenities, baggageAllowance: $baggageAllowance, basePriceCents: $basePriceCents, availableSeatsCount: $availableSeatsCount, totalSeatsCount: $totalSeatsCount, status: $status, isBestOption: $isBestOption)';
}


}

/// @nodoc
abstract mixin class _$TripSummaryCopyWith<$Res> implements $TripSummaryCopyWith<$Res> {
  factory _$TripSummaryCopyWith(_TripSummary value, $Res Function(_TripSummary) _then) = __$TripSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String tenantId, String routeName, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, int durationMinutes, VehicleType vehicleType, String categoryLabel, String vehicleModel, List<String> amenities, String baggageAllowance, int basePriceCents, int availableSeatsCount, int totalSeatsCount, TripStatus status, bool isBestOption
});




}
/// @nodoc
class __$TripSummaryCopyWithImpl<$Res>
    implements _$TripSummaryCopyWith<$Res> {
  __$TripSummaryCopyWithImpl(this._self, this._then);

  final _TripSummary _self;
  final $Res Function(_TripSummary) _then;

/// Create a copy of TripSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? routeName = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? durationMinutes = null,Object? vehicleType = null,Object? categoryLabel = null,Object? vehicleModel = null,Object? amenities = null,Object? baggageAllowance = null,Object? basePriceCents = null,Object? availableSeatsCount = null,Object? totalSeatsCount = null,Object? status = null,Object? isBestOption = null,}) {
  return _then(_TripSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,routeName: null == routeName ? _self.routeName : routeName // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,baggageAllowance: null == baggageAllowance ? _self.baggageAllowance : baggageAllowance // ignore: cast_nullable_to_non_nullable
as String,basePriceCents: null == basePriceCents ? _self.basePriceCents : basePriceCents // ignore: cast_nullable_to_non_nullable
as int,availableSeatsCount: null == availableSeatsCount ? _self.availableSeatsCount : availableSeatsCount // ignore: cast_nullable_to_non_nullable
as int,totalSeatsCount: null == totalSeatsCount ? _self.totalSeatsCount : totalSeatsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,isBestOption: null == isBestOption ? _self.isBestOption : isBestOption // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TripDetails {

 String get id; String get tenantId; String get routeName; String get originCity; String get originState; String get destinationCity; String get destinationState; DateTime get departsAt; DateTime get arrivesAt; int get durationMinutes; VehicleType get vehicleType; String get categoryLabel; String get vehicleModel; List<String> get amenities; String get baggageAllowance; int get basePriceCents; int get availableSeatsCount; int get totalSeatsCount; TripStatus get status; bool get isBestOption; List<TripStop> get stops; String get cancellationSummary; String get boardingInstructions;
/// Create a copy of TripDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDetailsCopyWith<TripDetails> get copyWith => _$TripDetailsCopyWithImpl<TripDetails>(this as TripDetails, _$identity);

  /// Serializes this TripDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDetails&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.routeName, _this.routeName) || other.routeName == _this.routeName)&&(identical(other.originCity, _this.originCity) || other.originCity == _this.originCity)&&(identical(other.originState, _this.originState) || other.originState == _this.originState)&&(identical(other.destinationCity, _this.destinationCity) || other.destinationCity == _this.destinationCity)&&(identical(other.destinationState, _this.destinationState) || other.destinationState == _this.destinationState)&&(identical(other.departsAt, _this.departsAt) || other.departsAt == _this.departsAt)&&(identical(other.arrivesAt, _this.arrivesAt) || other.arrivesAt == _this.arrivesAt)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.vehicleType, _this.vehicleType) || other.vehicleType == _this.vehicleType)&&(identical(other.categoryLabel, _this.categoryLabel) || other.categoryLabel == _this.categoryLabel)&&(identical(other.vehicleModel, _this.vehicleModel) || other.vehicleModel == _this.vehicleModel)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&(identical(other.baggageAllowance, _this.baggageAllowance) || other.baggageAllowance == _this.baggageAllowance)&&(identical(other.basePriceCents, _this.basePriceCents) || other.basePriceCents == _this.basePriceCents)&&(identical(other.availableSeatsCount, _this.availableSeatsCount) || other.availableSeatsCount == _this.availableSeatsCount)&&(identical(other.totalSeatsCount, _this.totalSeatsCount) || other.totalSeatsCount == _this.totalSeatsCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isBestOption, _this.isBestOption) || other.isBestOption == _this.isBestOption)&&const DeepCollectionEquality().equals(other.stops, _this.stops)&&(identical(other.cancellationSummary, _this.cancellationSummary) || other.cancellationSummary == _this.cancellationSummary)&&(identical(other.boardingInstructions, _this.boardingInstructions) || other.boardingInstructions == _this.boardingInstructions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripDetails;
  return Object.hashAll([runtimeType,_this.id,_this.tenantId,_this.routeName,_this.originCity,_this.originState,_this.destinationCity,_this.destinationState,_this.departsAt,_this.arrivesAt,_this.durationMinutes,_this.vehicleType,_this.categoryLabel,_this.vehicleModel,const DeepCollectionEquality().hash(_this.amenities),_this.baggageAllowance,_this.basePriceCents,_this.availableSeatsCount,_this.totalSeatsCount,_this.status,_this.isBestOption,const DeepCollectionEquality().hash(_this.stops),_this.cancellationSummary,_this.boardingInstructions]);
}

@override
String toString() {
  final _this = this as TripDetails;
  return 'TripDetails(id: ${_this.id}, tenantId: ${_this.tenantId}, routeName: ${_this.routeName}, originCity: ${_this.originCity}, originState: ${_this.originState}, destinationCity: ${_this.destinationCity}, destinationState: ${_this.destinationState}, departsAt: ${_this.departsAt}, arrivesAt: ${_this.arrivesAt}, durationMinutes: ${_this.durationMinutes}, vehicleType: ${_this.vehicleType}, categoryLabel: ${_this.categoryLabel}, vehicleModel: ${_this.vehicleModel}, amenities: ${_this.amenities}, baggageAllowance: ${_this.baggageAllowance}, basePriceCents: ${_this.basePriceCents}, availableSeatsCount: ${_this.availableSeatsCount}, totalSeatsCount: ${_this.totalSeatsCount}, status: ${_this.status}, isBestOption: ${_this.isBestOption}, stops: ${_this.stops}, cancellationSummary: ${_this.cancellationSummary}, boardingInstructions: ${_this.boardingInstructions})';
}


}

/// @nodoc
abstract mixin class $TripDetailsCopyWith<$Res>  {
  factory $TripDetailsCopyWith(TripDetails value, $Res Function(TripDetails) _then) = _$TripDetailsCopyWithImpl;
@useResult
$Res call({
 String id, String tenantId, String routeName, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, int durationMinutes, VehicleType vehicleType, String categoryLabel, String vehicleModel, List<String> amenities, String baggageAllowance, int basePriceCents, int availableSeatsCount, int totalSeatsCount, TripStatus status, bool isBestOption, List<TripStop> stops, String cancellationSummary, String boardingInstructions
});




}
/// @nodoc
class _$TripDetailsCopyWithImpl<$Res>
    implements $TripDetailsCopyWith<$Res> {
  _$TripDetailsCopyWithImpl(this._self, this._then);

  final TripDetails _self;
  final $Res Function(TripDetails) _then;

/// Create a copy of TripDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? routeName = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? durationMinutes = null,Object? vehicleType = null,Object? categoryLabel = null,Object? vehicleModel = null,Object? amenities = null,Object? baggageAllowance = null,Object? basePriceCents = null,Object? availableSeatsCount = null,Object? totalSeatsCount = null,Object? status = null,Object? isBestOption = null,Object? stops = null,Object? cancellationSummary = null,Object? boardingInstructions = null,}) {
  return _then(TripDetails(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,routeName: null == routeName ? _self.routeName : routeName // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,baggageAllowance: null == baggageAllowance ? _self.baggageAllowance : baggageAllowance // ignore: cast_nullable_to_non_nullable
as String,basePriceCents: null == basePriceCents ? _self.basePriceCents : basePriceCents // ignore: cast_nullable_to_non_nullable
as int,availableSeatsCount: null == availableSeatsCount ? _self.availableSeatsCount : availableSeatsCount // ignore: cast_nullable_to_non_nullable
as int,totalSeatsCount: null == totalSeatsCount ? _self.totalSeatsCount : totalSeatsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,isBestOption: null == isBestOption ? _self.isBestOption : isBestOption // ignore: cast_nullable_to_non_nullable
as bool,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as List<TripStop>,cancellationSummary: null == cancellationSummary ? _self.cancellationSummary : cancellationSummary // ignore: cast_nullable_to_non_nullable
as String,boardingInstructions: null == boardingInstructions ? _self.boardingInstructions : boardingInstructions // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TripDetails].
extension TripDetailsPatterns on TripDetails {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDetails() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDetails value)  $default,){
final _that = this;
switch (_that) {
case _TripDetails():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDetails value)?  $default,){
final _that = this;
switch (_that) {
case _TripDetails() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption,  List<TripStop> stops,  String cancellationSummary,  String boardingInstructions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDetails() when $default != null:
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption,_that.stops,_that.cancellationSummary,_that.boardingInstructions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption,  List<TripStop> stops,  String cancellationSummary,  String boardingInstructions)  $default,) {final _that = this;
switch (_that) {
case _TripDetails():
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption,_that.stops,_that.cancellationSummary,_that.boardingInstructions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tenantId,  String routeName,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  int durationMinutes,  VehicleType vehicleType,  String categoryLabel,  String vehicleModel,  List<String> amenities,  String baggageAllowance,  int basePriceCents,  int availableSeatsCount,  int totalSeatsCount,  TripStatus status,  bool isBestOption,  List<TripStop> stops,  String cancellationSummary,  String boardingInstructions)?  $default,) {final _that = this;
switch (_that) {
case _TripDetails() when $default != null:
return $default(_that.id,_that.tenantId,_that.routeName,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.durationMinutes,_that.vehicleType,_that.categoryLabel,_that.vehicleModel,_that.amenities,_that.baggageAllowance,_that.basePriceCents,_that.availableSeatsCount,_that.totalSeatsCount,_that.status,_that.isBestOption,_that.stops,_that.cancellationSummary,_that.boardingInstructions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripDetails implements TripDetails {
  const _TripDetails({required this.id, required this.tenantId, required this.routeName, required this.originCity, required this.originState, required this.destinationCity, required this.destinationState, required this.departsAt, required this.arrivesAt, required this.durationMinutes, required this.vehicleType, required this.categoryLabel, required this.vehicleModel, required  List<String> amenities, required this.baggageAllowance, required this.basePriceCents, required this.availableSeatsCount, required this.totalSeatsCount, required this.status, this.isBestOption = false, required  List<TripStop> stops, required this.cancellationSummary, required this.boardingInstructions}): _amenities = amenities,_stops = stops;
  factory _TripDetails.fromJson(Map<String, dynamic> json) => _$TripDetailsFromJson(json);

@override final  String id;
@override final  String tenantId;
@override final  String routeName;
@override final  String originCity;
@override final  String originState;
@override final  String destinationCity;
@override final  String destinationState;
@override final  DateTime departsAt;
@override final  DateTime arrivesAt;
@override final  int durationMinutes;
@override final  VehicleType vehicleType;
@override final  String categoryLabel;
@override final  String vehicleModel;
 final  List<String> _amenities;
@override List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

@override final  String baggageAllowance;
@override final  int basePriceCents;
@override final  int availableSeatsCount;
@override final  int totalSeatsCount;
@override final  TripStatus status;
@override@JsonKey() final  bool isBestOption;
 final  List<TripStop> _stops;
@override List<TripStop> get stops {
  if (_stops is EqualUnmodifiableListView) return _stops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stops);
}

@override final  String cancellationSummary;
@override final  String boardingInstructions;

/// Create a copy of TripDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDetailsCopyWith<_TripDetails> get copyWith => __$TripDetailsCopyWithImpl<_TripDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDetails&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.routeName, routeName) || other.routeName == routeName)&&(identical(other.originCity, originCity) || other.originCity == originCity)&&(identical(other.originState, originState) || other.originState == originState)&&(identical(other.destinationCity, destinationCity) || other.destinationCity == destinationCity)&&(identical(other.destinationState, destinationState) || other.destinationState == destinationState)&&(identical(other.departsAt, departsAt) || other.departsAt == departsAt)&&(identical(other.arrivesAt, arrivesAt) || other.arrivesAt == arrivesAt)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.vehicleType, vehicleType) || other.vehicleType == vehicleType)&&(identical(other.categoryLabel, categoryLabel) || other.categoryLabel == categoryLabel)&&(identical(other.vehicleModel, vehicleModel) || other.vehicleModel == vehicleModel)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&(identical(other.baggageAllowance, baggageAllowance) || other.baggageAllowance == baggageAllowance)&&(identical(other.basePriceCents, basePriceCents) || other.basePriceCents == basePriceCents)&&(identical(other.availableSeatsCount, availableSeatsCount) || other.availableSeatsCount == availableSeatsCount)&&(identical(other.totalSeatsCount, totalSeatsCount) || other.totalSeatsCount == totalSeatsCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.isBestOption, isBestOption) || other.isBestOption == isBestOption)&&const DeepCollectionEquality().equals(other.stops, _stops)&&(identical(other.cancellationSummary, cancellationSummary) || other.cancellationSummary == cancellationSummary)&&(identical(other.boardingInstructions, boardingInstructions) || other.boardingInstructions == boardingInstructions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,tenantId,routeName,originCity,originState,destinationCity,destinationState,departsAt,arrivesAt,durationMinutes,vehicleType,categoryLabel,vehicleModel,const DeepCollectionEquality().hash(_amenities),baggageAllowance,basePriceCents,availableSeatsCount,totalSeatsCount,status,isBestOption,const DeepCollectionEquality().hash(_stops),cancellationSummary,boardingInstructions]);
}

@override
String toString() {
    return 'TripDetails(id: $id, tenantId: $tenantId, routeName: $routeName, originCity: $originCity, originState: $originState, destinationCity: $destinationCity, destinationState: $destinationState, departsAt: $departsAt, arrivesAt: $arrivesAt, durationMinutes: $durationMinutes, vehicleType: $vehicleType, categoryLabel: $categoryLabel, vehicleModel: $vehicleModel, amenities: $amenities, baggageAllowance: $baggageAllowance, basePriceCents: $basePriceCents, availableSeatsCount: $availableSeatsCount, totalSeatsCount: $totalSeatsCount, status: $status, isBestOption: $isBestOption, stops: $stops, cancellationSummary: $cancellationSummary, boardingInstructions: $boardingInstructions)';
}


}

/// @nodoc
abstract mixin class _$TripDetailsCopyWith<$Res> implements $TripDetailsCopyWith<$Res> {
  factory _$TripDetailsCopyWith(_TripDetails value, $Res Function(_TripDetails) _then) = __$TripDetailsCopyWithImpl;
@override @useResult
$Res call({
 String id, String tenantId, String routeName, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, int durationMinutes, VehicleType vehicleType, String categoryLabel, String vehicleModel, List<String> amenities, String baggageAllowance, int basePriceCents, int availableSeatsCount, int totalSeatsCount, TripStatus status, bool isBestOption, List<TripStop> stops, String cancellationSummary, String boardingInstructions
});




}
/// @nodoc
class __$TripDetailsCopyWithImpl<$Res>
    implements _$TripDetailsCopyWith<$Res> {
  __$TripDetailsCopyWithImpl(this._self, this._then);

  final _TripDetails _self;
  final $Res Function(_TripDetails) _then;

/// Create a copy of TripDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? routeName = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? durationMinutes = null,Object? vehicleType = null,Object? categoryLabel = null,Object? vehicleModel = null,Object? amenities = null,Object? baggageAllowance = null,Object? basePriceCents = null,Object? availableSeatsCount = null,Object? totalSeatsCount = null,Object? status = null,Object? isBestOption = null,Object? stops = null,Object? cancellationSummary = null,Object? boardingInstructions = null,}) {
  return _then(_TripDetails(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,routeName: null == routeName ? _self.routeName : routeName // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,baggageAllowance: null == baggageAllowance ? _self.baggageAllowance : baggageAllowance // ignore: cast_nullable_to_non_nullable
as String,basePriceCents: null == basePriceCents ? _self.basePriceCents : basePriceCents // ignore: cast_nullable_to_non_nullable
as int,availableSeatsCount: null == availableSeatsCount ? _self.availableSeatsCount : availableSeatsCount // ignore: cast_nullable_to_non_nullable
as int,totalSeatsCount: null == totalSeatsCount ? _self.totalSeatsCount : totalSeatsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,isBestOption: null == isBestOption ? _self.isBestOption : isBestOption // ignore: cast_nullable_to_non_nullable
as bool,stops: null == stops ? _self._stops : stops // ignore: cast_nullable_to_non_nullable
as List<TripStop>,cancellationSummary: null == cancellationSummary ? _self.cancellationSummary : cancellationSummary // ignore: cast_nullable_to_non_nullable
as String,boardingInstructions: null == boardingInstructions ? _self.boardingInstructions : boardingInstructions // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TripSeat {

 String get id; String get tripId; String get label; int get row; int get col; int get deck; bool get isAccessible; bool get isBlocked; SeatStatus get status; bool get heldByCurrentUser; DateTime? get holdExpiresAt;
/// Create a copy of TripSeat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripSeatCopyWith<TripSeat> get copyWith => _$TripSeatCopyWithImpl<TripSeat>(this as TripSeat, _$identity);

  /// Serializes this TripSeat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripSeat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripSeat&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.row, _this.row) || other.row == _this.row)&&(identical(other.col, _this.col) || other.col == _this.col)&&(identical(other.deck, _this.deck) || other.deck == _this.deck)&&(identical(other.isAccessible, _this.isAccessible) || other.isAccessible == _this.isAccessible)&&(identical(other.isBlocked, _this.isBlocked) || other.isBlocked == _this.isBlocked)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.heldByCurrentUser, _this.heldByCurrentUser) || other.heldByCurrentUser == _this.heldByCurrentUser)&&(identical(other.holdExpiresAt, _this.holdExpiresAt) || other.holdExpiresAt == _this.holdExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripSeat;
  return Object.hash(runtimeType,_this.id,_this.tripId,_this.label,_this.row,_this.col,_this.deck,_this.isAccessible,_this.isBlocked,_this.status,_this.heldByCurrentUser,_this.holdExpiresAt);
}

@override
String toString() {
  final _this = this as TripSeat;
  return 'TripSeat(id: ${_this.id}, tripId: ${_this.tripId}, label: ${_this.label}, row: ${_this.row}, col: ${_this.col}, deck: ${_this.deck}, isAccessible: ${_this.isAccessible}, isBlocked: ${_this.isBlocked}, status: ${_this.status}, heldByCurrentUser: ${_this.heldByCurrentUser}, holdExpiresAt: ${_this.holdExpiresAt})';
}


}

/// @nodoc
abstract mixin class $TripSeatCopyWith<$Res>  {
  factory $TripSeatCopyWith(TripSeat value, $Res Function(TripSeat) _then) = _$TripSeatCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, String label, int row, int col, int deck, bool isAccessible, bool isBlocked, SeatStatus status, bool heldByCurrentUser, DateTime? holdExpiresAt
});




}
/// @nodoc
class _$TripSeatCopyWithImpl<$Res>
    implements $TripSeatCopyWith<$Res> {
  _$TripSeatCopyWithImpl(this._self, this._then);

  final TripSeat _self;
  final $Res Function(TripSeat) _then;

/// Create a copy of TripSeat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? label = null,Object? row = null,Object? col = null,Object? deck = null,Object? isAccessible = null,Object? isBlocked = null,Object? status = null,Object? heldByCurrentUser = null,Object? holdExpiresAt = freezed,}) {
  return _then(TripSeat(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,deck: null == deck ? _self.deck : deck // ignore: cast_nullable_to_non_nullable
as int,isAccessible: null == isAccessible ? _self.isAccessible : isAccessible // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SeatStatus,heldByCurrentUser: null == heldByCurrentUser ? _self.heldByCurrentUser : heldByCurrentUser // ignore: cast_nullable_to_non_nullable
as bool,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripSeat].
extension TripSeatPatterns on TripSeat {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripSeat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripSeat() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripSeat value)  $default,){
final _that = this;
switch (_that) {
case _TripSeat():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripSeat value)?  $default,){
final _that = this;
switch (_that) {
case _TripSeat() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  String label,  int row,  int col,  int deck,  bool isAccessible,  bool isBlocked,  SeatStatus status,  bool heldByCurrentUser,  DateTime? holdExpiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripSeat() when $default != null:
return $default(_that.id,_that.tripId,_that.label,_that.row,_that.col,_that.deck,_that.isAccessible,_that.isBlocked,_that.status,_that.heldByCurrentUser,_that.holdExpiresAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  String label,  int row,  int col,  int deck,  bool isAccessible,  bool isBlocked,  SeatStatus status,  bool heldByCurrentUser,  DateTime? holdExpiresAt)  $default,) {final _that = this;
switch (_that) {
case _TripSeat():
return $default(_that.id,_that.tripId,_that.label,_that.row,_that.col,_that.deck,_that.isAccessible,_that.isBlocked,_that.status,_that.heldByCurrentUser,_that.holdExpiresAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  String label,  int row,  int col,  int deck,  bool isAccessible,  bool isBlocked,  SeatStatus status,  bool heldByCurrentUser,  DateTime? holdExpiresAt)?  $default,) {final _that = this;
switch (_that) {
case _TripSeat() when $default != null:
return $default(_that.id,_that.tripId,_that.label,_that.row,_that.col,_that.deck,_that.isAccessible,_that.isBlocked,_that.status,_that.heldByCurrentUser,_that.holdExpiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripSeat implements TripSeat {
  const _TripSeat({required this.id, required this.tripId, required this.label, required this.row, required this.col, this.deck = 1, this.isAccessible = false, this.isBlocked = false, required this.status, this.heldByCurrentUser = false, this.holdExpiresAt});
  factory _TripSeat.fromJson(Map<String, dynamic> json) => _$TripSeatFromJson(json);

@override final  String id;
@override final  String tripId;
@override final  String label;
@override final  int row;
@override final  int col;
@override@JsonKey() final  int deck;
@override@JsonKey() final  bool isAccessible;
@override@JsonKey() final  bool isBlocked;
@override final  SeatStatus status;
@override@JsonKey() final  bool heldByCurrentUser;
@override final  DateTime? holdExpiresAt;

/// Create a copy of TripSeat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripSeatCopyWith<_TripSeat> get copyWith => __$TripSeatCopyWithImpl<_TripSeat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripSeatToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripSeat&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.label, label) || other.label == label)&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col)&&(identical(other.deck, deck) || other.deck == deck)&&(identical(other.isAccessible, isAccessible) || other.isAccessible == isAccessible)&&(identical(other.isBlocked, isBlocked) || other.isBlocked == isBlocked)&&(identical(other.status, status) || other.status == status)&&(identical(other.heldByCurrentUser, heldByCurrentUser) || other.heldByCurrentUser == heldByCurrentUser)&&(identical(other.holdExpiresAt, holdExpiresAt) || other.holdExpiresAt == holdExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tripId,label,row,col,deck,isAccessible,isBlocked,status,heldByCurrentUser,holdExpiresAt);
}

@override
String toString() {
    return 'TripSeat(id: $id, tripId: $tripId, label: $label, row: $row, col: $col, deck: $deck, isAccessible: $isAccessible, isBlocked: $isBlocked, status: $status, heldByCurrentUser: $heldByCurrentUser, holdExpiresAt: $holdExpiresAt)';
}


}

/// @nodoc
abstract mixin class _$TripSeatCopyWith<$Res> implements $TripSeatCopyWith<$Res> {
  factory _$TripSeatCopyWith(_TripSeat value, $Res Function(_TripSeat) _then) = __$TripSeatCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, String label, int row, int col, int deck, bool isAccessible, bool isBlocked, SeatStatus status, bool heldByCurrentUser, DateTime? holdExpiresAt
});




}
/// @nodoc
class __$TripSeatCopyWithImpl<$Res>
    implements _$TripSeatCopyWith<$Res> {
  __$TripSeatCopyWithImpl(this._self, this._then);

  final _TripSeat _self;
  final $Res Function(_TripSeat) _then;

/// Create a copy of TripSeat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? label = null,Object? row = null,Object? col = null,Object? deck = null,Object? isAccessible = null,Object? isBlocked = null,Object? status = null,Object? heldByCurrentUser = null,Object? holdExpiresAt = freezed,}) {
  return _then(_TripSeat(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,deck: null == deck ? _self.deck : deck // ignore: cast_nullable_to_non_nullable
as int,isAccessible: null == isAccessible ? _self.isAccessible : isAccessible // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SeatStatus,heldByCurrentUser: null == heldByCurrentUser ? _self.heldByCurrentUser : heldByCurrentUser // ignore: cast_nullable_to_non_nullable
as bool,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PassengerTicketInput {

 String get tripSeatId; String get seatLabel; String get fullName; String get cpf; String? get birthDate; String get boardingStopId; String get alightingStopId;
/// Create a copy of PassengerTicketInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassengerTicketInputCopyWith<PassengerTicketInput> get copyWith => _$PassengerTicketInputCopyWithImpl<PassengerTicketInput>(this as PassengerTicketInput, _$identity);

  /// Serializes this PassengerTicketInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PassengerTicketInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassengerTicketInput&&(identical(other.tripSeatId, _this.tripSeatId) || other.tripSeatId == _this.tripSeatId)&&(identical(other.seatLabel, _this.seatLabel) || other.seatLabel == _this.seatLabel)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.cpf, _this.cpf) || other.cpf == _this.cpf)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.boardingStopId, _this.boardingStopId) || other.boardingStopId == _this.boardingStopId)&&(identical(other.alightingStopId, _this.alightingStopId) || other.alightingStopId == _this.alightingStopId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PassengerTicketInput;
  return Object.hash(runtimeType,_this.tripSeatId,_this.seatLabel,_this.fullName,_this.cpf,_this.birthDate,_this.boardingStopId,_this.alightingStopId);
}

@override
String toString() {
  final _this = this as PassengerTicketInput;
  return 'PassengerTicketInput(tripSeatId: ${_this.tripSeatId}, seatLabel: ${_this.seatLabel}, fullName: ${_this.fullName}, cpf: ${_this.cpf}, birthDate: ${_this.birthDate}, boardingStopId: ${_this.boardingStopId}, alightingStopId: ${_this.alightingStopId})';
}


}

/// @nodoc
abstract mixin class $PassengerTicketInputCopyWith<$Res>  {
  factory $PassengerTicketInputCopyWith(PassengerTicketInput value, $Res Function(PassengerTicketInput) _then) = _$PassengerTicketInputCopyWithImpl;
@useResult
$Res call({
 String tripSeatId, String seatLabel, String fullName, String cpf, String? birthDate, String boardingStopId, String alightingStopId
});




}
/// @nodoc
class _$PassengerTicketInputCopyWithImpl<$Res>
    implements $PassengerTicketInputCopyWith<$Res> {
  _$PassengerTicketInputCopyWithImpl(this._self, this._then);

  final PassengerTicketInput _self;
  final $Res Function(PassengerTicketInput) _then;

/// Create a copy of PassengerTicketInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripSeatId = null,Object? seatLabel = null,Object? fullName = null,Object? cpf = null,Object? birthDate = freezed,Object? boardingStopId = null,Object? alightingStopId = null,}) {
  return _then(PassengerTicketInput(
tripSeatId: null == tripSeatId ? _self.tripSeatId : tripSeatId // ignore: cast_nullable_to_non_nullable
as String,seatLabel: null == seatLabel ? _self.seatLabel : seatLabel // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,cpf: null == cpf ? _self.cpf : cpf // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,boardingStopId: null == boardingStopId ? _self.boardingStopId : boardingStopId // ignore: cast_nullable_to_non_nullable
as String,alightingStopId: null == alightingStopId ? _self.alightingStopId : alightingStopId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PassengerTicketInput].
extension PassengerTicketInputPatterns on PassengerTicketInput {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassengerTicketInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassengerTicketInput() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassengerTicketInput value)  $default,){
final _that = this;
switch (_that) {
case _PassengerTicketInput():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassengerTicketInput value)?  $default,){
final _that = this;
switch (_that) {
case _PassengerTicketInput() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripSeatId,  String seatLabel,  String fullName,  String cpf,  String? birthDate,  String boardingStopId,  String alightingStopId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassengerTicketInput() when $default != null:
return $default(_that.tripSeatId,_that.seatLabel,_that.fullName,_that.cpf,_that.birthDate,_that.boardingStopId,_that.alightingStopId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripSeatId,  String seatLabel,  String fullName,  String cpf,  String? birthDate,  String boardingStopId,  String alightingStopId)  $default,) {final _that = this;
switch (_that) {
case _PassengerTicketInput():
return $default(_that.tripSeatId,_that.seatLabel,_that.fullName,_that.cpf,_that.birthDate,_that.boardingStopId,_that.alightingStopId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripSeatId,  String seatLabel,  String fullName,  String cpf,  String? birthDate,  String boardingStopId,  String alightingStopId)?  $default,) {final _that = this;
switch (_that) {
case _PassengerTicketInput() when $default != null:
return $default(_that.tripSeatId,_that.seatLabel,_that.fullName,_that.cpf,_that.birthDate,_that.boardingStopId,_that.alightingStopId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PassengerTicketInput implements PassengerTicketInput {
  const _PassengerTicketInput({required this.tripSeatId, required this.seatLabel, required this.fullName, required this.cpf, this.birthDate, required this.boardingStopId, required this.alightingStopId});
  factory _PassengerTicketInput.fromJson(Map<String, dynamic> json) => _$PassengerTicketInputFromJson(json);

@override final  String tripSeatId;
@override final  String seatLabel;
@override final  String fullName;
@override final  String cpf;
@override final  String? birthDate;
@override final  String boardingStopId;
@override final  String alightingStopId;

/// Create a copy of PassengerTicketInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassengerTicketInputCopyWith<_PassengerTicketInput> get copyWith => __$PassengerTicketInputCopyWithImpl<_PassengerTicketInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PassengerTicketInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassengerTicketInput&&(identical(other.tripSeatId, tripSeatId) || other.tripSeatId == tripSeatId)&&(identical(other.seatLabel, seatLabel) || other.seatLabel == seatLabel)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.cpf, cpf) || other.cpf == cpf)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.boardingStopId, boardingStopId) || other.boardingStopId == boardingStopId)&&(identical(other.alightingStopId, alightingStopId) || other.alightingStopId == alightingStopId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripSeatId,seatLabel,fullName,cpf,birthDate,boardingStopId,alightingStopId);
}

@override
String toString() {
    return 'PassengerTicketInput(tripSeatId: $tripSeatId, seatLabel: $seatLabel, fullName: $fullName, cpf: $cpf, birthDate: $birthDate, boardingStopId: $boardingStopId, alightingStopId: $alightingStopId)';
}


}

/// @nodoc
abstract mixin class _$PassengerTicketInputCopyWith<$Res> implements $PassengerTicketInputCopyWith<$Res> {
  factory _$PassengerTicketInputCopyWith(_PassengerTicketInput value, $Res Function(_PassengerTicketInput) _then) = __$PassengerTicketInputCopyWithImpl;
@override @useResult
$Res call({
 String tripSeatId, String seatLabel, String fullName, String cpf, String? birthDate, String boardingStopId, String alightingStopId
});




}
/// @nodoc
class __$PassengerTicketInputCopyWithImpl<$Res>
    implements _$PassengerTicketInputCopyWith<$Res> {
  __$PassengerTicketInputCopyWithImpl(this._self, this._then);

  final _PassengerTicketInput _self;
  final $Res Function(_PassengerTicketInput) _then;

/// Create a copy of PassengerTicketInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripSeatId = null,Object? seatLabel = null,Object? fullName = null,Object? cpf = null,Object? birthDate = freezed,Object? boardingStopId = null,Object? alightingStopId = null,}) {
  return _then(_PassengerTicketInput(
tripSeatId: null == tripSeatId ? _self.tripSeatId : tripSeatId // ignore: cast_nullable_to_non_nullable
as String,seatLabel: null == seatLabel ? _self.seatLabel : seatLabel // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,cpf: null == cpf ? _self.cpf : cpf // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,boardingStopId: null == boardingStopId ? _self.boardingStopId : boardingStopId // ignore: cast_nullable_to_non_nullable
as String,alightingStopId: null == alightingStopId ? _self.alightingStopId : alightingStopId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservationRecord {

 String get id; String get tenantId; String get buyerId; String get tripId; ReservationStatus get status; int get totalCents; int get discountCents; int get convenienceFeeCents; String? get couponCode; String get idempotencyKey; List<PassengerTicketInput> get passengers; List<String> get holdIds; DateTime get createdAt;
/// Create a copy of ReservationRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservationRecordCopyWith<ReservationRecord> get copyWith => _$ReservationRecordCopyWithImpl<ReservationRecord>(this as ReservationRecord, _$identity);

  /// Serializes this ReservationRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservationRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservationRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.totalCents, _this.totalCents) || other.totalCents == _this.totalCents)&&(identical(other.discountCents, _this.discountCents) || other.discountCents == _this.discountCents)&&(identical(other.convenienceFeeCents, _this.convenienceFeeCents) || other.convenienceFeeCents == _this.convenienceFeeCents)&&(identical(other.couponCode, _this.couponCode) || other.couponCode == _this.couponCode)&&(identical(other.idempotencyKey, _this.idempotencyKey) || other.idempotencyKey == _this.idempotencyKey)&&const DeepCollectionEquality().equals(other.passengers, _this.passengers)&&const DeepCollectionEquality().equals(other.holdIds, _this.holdIds)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservationRecord;
  return Object.hash(runtimeType,_this.id,_this.tenantId,_this.buyerId,_this.tripId,_this.status,_this.totalCents,_this.discountCents,_this.convenienceFeeCents,_this.couponCode,_this.idempotencyKey,const DeepCollectionEquality().hash(_this.passengers),const DeepCollectionEquality().hash(_this.holdIds),_this.createdAt);
}

@override
String toString() {
  final _this = this as ReservationRecord;
  return 'ReservationRecord(id: ${_this.id}, tenantId: ${_this.tenantId}, buyerId: ${_this.buyerId}, tripId: ${_this.tripId}, status: ${_this.status}, totalCents: ${_this.totalCents}, discountCents: ${_this.discountCents}, convenienceFeeCents: ${_this.convenienceFeeCents}, couponCode: ${_this.couponCode}, idempotencyKey: ${_this.idempotencyKey}, passengers: ${_this.passengers}, holdIds: ${_this.holdIds}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReservationRecordCopyWith<$Res>  {
  factory $ReservationRecordCopyWith(ReservationRecord value, $Res Function(ReservationRecord) _then) = _$ReservationRecordCopyWithImpl;
@useResult
$Res call({
 String id, String tenantId, String buyerId, String tripId, ReservationStatus status, int totalCents, int discountCents, int convenienceFeeCents, String? couponCode, String idempotencyKey, List<PassengerTicketInput> passengers, List<String> holdIds, DateTime createdAt
});




}
/// @nodoc
class _$ReservationRecordCopyWithImpl<$Res>
    implements $ReservationRecordCopyWith<$Res> {
  _$ReservationRecordCopyWithImpl(this._self, this._then);

  final ReservationRecord _self;
  final $Res Function(ReservationRecord) _then;

/// Create a copy of ReservationRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? buyerId = null,Object? tripId = null,Object? status = null,Object? totalCents = null,Object? discountCents = null,Object? convenienceFeeCents = null,Object? couponCode = freezed,Object? idempotencyKey = null,Object? passengers = null,Object? holdIds = null,Object? createdAt = null,}) {
  return _then(ReservationRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReservationStatus,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,discountCents: null == discountCents ? _self.discountCents : discountCents // ignore: cast_nullable_to_non_nullable
as int,convenienceFeeCents: null == convenienceFeeCents ? _self.convenienceFeeCents : convenienceFeeCents // ignore: cast_nullable_to_non_nullable
as int,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,passengers: null == passengers ? _self.passengers : passengers // ignore: cast_nullable_to_non_nullable
as List<PassengerTicketInput>,holdIds: null == holdIds ? _self.holdIds : holdIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservationRecord].
extension ReservationRecordPatterns on ReservationRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservationRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservationRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservationRecord value)  $default,){
final _that = this;
switch (_that) {
case _ReservationRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservationRecord value)?  $default,){
final _that = this;
switch (_that) {
case _ReservationRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tenantId,  String buyerId,  String tripId,  ReservationStatus status,  int totalCents,  int discountCents,  int convenienceFeeCents,  String? couponCode,  String idempotencyKey,  List<PassengerTicketInput> passengers,  List<String> holdIds,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservationRecord() when $default != null:
return $default(_that.id,_that.tenantId,_that.buyerId,_that.tripId,_that.status,_that.totalCents,_that.discountCents,_that.convenienceFeeCents,_that.couponCode,_that.idempotencyKey,_that.passengers,_that.holdIds,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tenantId,  String buyerId,  String tripId,  ReservationStatus status,  int totalCents,  int discountCents,  int convenienceFeeCents,  String? couponCode,  String idempotencyKey,  List<PassengerTicketInput> passengers,  List<String> holdIds,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReservationRecord():
return $default(_that.id,_that.tenantId,_that.buyerId,_that.tripId,_that.status,_that.totalCents,_that.discountCents,_that.convenienceFeeCents,_that.couponCode,_that.idempotencyKey,_that.passengers,_that.holdIds,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tenantId,  String buyerId,  String tripId,  ReservationStatus status,  int totalCents,  int discountCents,  int convenienceFeeCents,  String? couponCode,  String idempotencyKey,  List<PassengerTicketInput> passengers,  List<String> holdIds,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReservationRecord() when $default != null:
return $default(_that.id,_that.tenantId,_that.buyerId,_that.tripId,_that.status,_that.totalCents,_that.discountCents,_that.convenienceFeeCents,_that.couponCode,_that.idempotencyKey,_that.passengers,_that.holdIds,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservationRecord implements ReservationRecord {
  const _ReservationRecord({required this.id, required this.tenantId, required this.buyerId, required this.tripId, required this.status, required this.totalCents, required this.discountCents, required this.convenienceFeeCents, this.couponCode, required this.idempotencyKey, required  List<PassengerTicketInput> passengers, required  List<String> holdIds, required this.createdAt}): _passengers = passengers,_holdIds = holdIds;
  factory _ReservationRecord.fromJson(Map<String, dynamic> json) => _$ReservationRecordFromJson(json);

@override final  String id;
@override final  String tenantId;
@override final  String buyerId;
@override final  String tripId;
@override final  ReservationStatus status;
@override final  int totalCents;
@override final  int discountCents;
@override final  int convenienceFeeCents;
@override final  String? couponCode;
@override final  String idempotencyKey;
 final  List<PassengerTicketInput> _passengers;
@override List<PassengerTicketInput> get passengers {
  if (_passengers is EqualUnmodifiableListView) return _passengers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_passengers);
}

 final  List<String> _holdIds;
@override List<String> get holdIds {
  if (_holdIds is EqualUnmodifiableListView) return _holdIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_holdIds);
}

@override final  DateTime createdAt;

/// Create a copy of ReservationRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservationRecordCopyWith<_ReservationRecord> get copyWith => __$ReservationRecordCopyWithImpl<_ReservationRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservationRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservationRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalCents, totalCents) || other.totalCents == totalCents)&&(identical(other.discountCents, discountCents) || other.discountCents == discountCents)&&(identical(other.convenienceFeeCents, convenienceFeeCents) || other.convenienceFeeCents == convenienceFeeCents)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.idempotencyKey, idempotencyKey) || other.idempotencyKey == idempotencyKey)&&const DeepCollectionEquality().equals(other.passengers, _passengers)&&const DeepCollectionEquality().equals(other.holdIds, _holdIds)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tenantId,buyerId,tripId,status,totalCents,discountCents,convenienceFeeCents,couponCode,idempotencyKey,const DeepCollectionEquality().hash(_passengers),const DeepCollectionEquality().hash(_holdIds),createdAt);
}

@override
String toString() {
    return 'ReservationRecord(id: $id, tenantId: $tenantId, buyerId: $buyerId, tripId: $tripId, status: $status, totalCents: $totalCents, discountCents: $discountCents, convenienceFeeCents: $convenienceFeeCents, couponCode: $couponCode, idempotencyKey: $idempotencyKey, passengers: $passengers, holdIds: $holdIds, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReservationRecordCopyWith<$Res> implements $ReservationRecordCopyWith<$Res> {
  factory _$ReservationRecordCopyWith(_ReservationRecord value, $Res Function(_ReservationRecord) _then) = __$ReservationRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String tenantId, String buyerId, String tripId, ReservationStatus status, int totalCents, int discountCents, int convenienceFeeCents, String? couponCode, String idempotencyKey, List<PassengerTicketInput> passengers, List<String> holdIds, DateTime createdAt
});




}
/// @nodoc
class __$ReservationRecordCopyWithImpl<$Res>
    implements _$ReservationRecordCopyWith<$Res> {
  __$ReservationRecordCopyWithImpl(this._self, this._then);

  final _ReservationRecord _self;
  final $Res Function(_ReservationRecord) _then;

/// Create a copy of ReservationRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? buyerId = null,Object? tripId = null,Object? status = null,Object? totalCents = null,Object? discountCents = null,Object? convenienceFeeCents = null,Object? couponCode = freezed,Object? idempotencyKey = null,Object? passengers = null,Object? holdIds = null,Object? createdAt = null,}) {
  return _then(_ReservationRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReservationStatus,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,discountCents: null == discountCents ? _self.discountCents : discountCents // ignore: cast_nullable_to_non_nullable
as int,convenienceFeeCents: null == convenienceFeeCents ? _self.convenienceFeeCents : convenienceFeeCents // ignore: cast_nullable_to_non_nullable
as int,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,passengers: null == passengers ? _self._passengers : passengers // ignore: cast_nullable_to_non_nullable
as List<PassengerTicketInput>,holdIds: null == holdIds ? _self._holdIds : holdIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PixPaymentRecord {

 String get id; String get reservationId; String get provider; String get providerPaymentId; PixPaymentStatus get status; int get amountCents; String get pixQrPayload; DateTime get expiresAt;
/// Create a copy of PixPaymentRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PixPaymentRecordCopyWith<PixPaymentRecord> get copyWith => _$PixPaymentRecordCopyWithImpl<PixPaymentRecord>(this as PixPaymentRecord, _$identity);

  /// Serializes this PixPaymentRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PixPaymentRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PixPaymentRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.reservationId, _this.reservationId) || other.reservationId == _this.reservationId)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.providerPaymentId, _this.providerPaymentId) || other.providerPaymentId == _this.providerPaymentId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.pixQrPayload, _this.pixQrPayload) || other.pixQrPayload == _this.pixQrPayload)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PixPaymentRecord;
  return Object.hash(runtimeType,_this.id,_this.reservationId,_this.provider,_this.providerPaymentId,_this.status,_this.amountCents,_this.pixQrPayload,_this.expiresAt);
}

@override
String toString() {
  final _this = this as PixPaymentRecord;
  return 'PixPaymentRecord(id: ${_this.id}, reservationId: ${_this.reservationId}, provider: ${_this.provider}, providerPaymentId: ${_this.providerPaymentId}, status: ${_this.status}, amountCents: ${_this.amountCents}, pixQrPayload: ${_this.pixQrPayload}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $PixPaymentRecordCopyWith<$Res>  {
  factory $PixPaymentRecordCopyWith(PixPaymentRecord value, $Res Function(PixPaymentRecord) _then) = _$PixPaymentRecordCopyWithImpl;
@useResult
$Res call({
 String id, String reservationId, String provider, String providerPaymentId, PixPaymentStatus status, int amountCents, String pixQrPayload, DateTime expiresAt
});




}
/// @nodoc
class _$PixPaymentRecordCopyWithImpl<$Res>
    implements $PixPaymentRecordCopyWith<$Res> {
  _$PixPaymentRecordCopyWithImpl(this._self, this._then);

  final PixPaymentRecord _self;
  final $Res Function(PixPaymentRecord) _then;

/// Create a copy of PixPaymentRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reservationId = null,Object? provider = null,Object? providerPaymentId = null,Object? status = null,Object? amountCents = null,Object? pixQrPayload = null,Object? expiresAt = null,}) {
  return _then(PixPaymentRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reservationId: null == reservationId ? _self.reservationId : reservationId // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerPaymentId: null == providerPaymentId ? _self.providerPaymentId : providerPaymentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PixPaymentStatus,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,pixQrPayload: null == pixQrPayload ? _self.pixQrPayload : pixQrPayload // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PixPaymentRecord].
extension PixPaymentRecordPatterns on PixPaymentRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PixPaymentRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PixPaymentRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PixPaymentRecord value)  $default,){
final _that = this;
switch (_that) {
case _PixPaymentRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PixPaymentRecord value)?  $default,){
final _that = this;
switch (_that) {
case _PixPaymentRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reservationId,  String provider,  String providerPaymentId,  PixPaymentStatus status,  int amountCents,  String pixQrPayload,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PixPaymentRecord() when $default != null:
return $default(_that.id,_that.reservationId,_that.provider,_that.providerPaymentId,_that.status,_that.amountCents,_that.pixQrPayload,_that.expiresAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reservationId,  String provider,  String providerPaymentId,  PixPaymentStatus status,  int amountCents,  String pixQrPayload,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _PixPaymentRecord():
return $default(_that.id,_that.reservationId,_that.provider,_that.providerPaymentId,_that.status,_that.amountCents,_that.pixQrPayload,_that.expiresAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reservationId,  String provider,  String providerPaymentId,  PixPaymentStatus status,  int amountCents,  String pixQrPayload,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _PixPaymentRecord() when $default != null:
return $default(_that.id,_that.reservationId,_that.provider,_that.providerPaymentId,_that.status,_that.amountCents,_that.pixQrPayload,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PixPaymentRecord implements PixPaymentRecord {
  const _PixPaymentRecord({required this.id, required this.reservationId, required this.provider, required this.providerPaymentId, required this.status, required this.amountCents, required this.pixQrPayload, required this.expiresAt});
  factory _PixPaymentRecord.fromJson(Map<String, dynamic> json) => _$PixPaymentRecordFromJson(json);

@override final  String id;
@override final  String reservationId;
@override final  String provider;
@override final  String providerPaymentId;
@override final  PixPaymentStatus status;
@override final  int amountCents;
@override final  String pixQrPayload;
@override final  DateTime expiresAt;

/// Create a copy of PixPaymentRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PixPaymentRecordCopyWith<_PixPaymentRecord> get copyWith => __$PixPaymentRecordCopyWithImpl<_PixPaymentRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PixPaymentRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PixPaymentRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.reservationId, reservationId) || other.reservationId == reservationId)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerPaymentId, providerPaymentId) || other.providerPaymentId == providerPaymentId)&&(identical(other.status, status) || other.status == status)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.pixQrPayload, pixQrPayload) || other.pixQrPayload == pixQrPayload)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,reservationId,provider,providerPaymentId,status,amountCents,pixQrPayload,expiresAt);
}

@override
String toString() {
    return 'PixPaymentRecord(id: $id, reservationId: $reservationId, provider: $provider, providerPaymentId: $providerPaymentId, status: $status, amountCents: $amountCents, pixQrPayload: $pixQrPayload, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$PixPaymentRecordCopyWith<$Res> implements $PixPaymentRecordCopyWith<$Res> {
  factory _$PixPaymentRecordCopyWith(_PixPaymentRecord value, $Res Function(_PixPaymentRecord) _then) = __$PixPaymentRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String reservationId, String provider, String providerPaymentId, PixPaymentStatus status, int amountCents, String pixQrPayload, DateTime expiresAt
});




}
/// @nodoc
class __$PixPaymentRecordCopyWithImpl<$Res>
    implements _$PixPaymentRecordCopyWith<$Res> {
  __$PixPaymentRecordCopyWithImpl(this._self, this._then);

  final _PixPaymentRecord _self;
  final $Res Function(_PixPaymentRecord) _then;

/// Create a copy of PixPaymentRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reservationId = null,Object? provider = null,Object? providerPaymentId = null,Object? status = null,Object? amountCents = null,Object? pixQrPayload = null,Object? expiresAt = null,}) {
  return _then(_PixPaymentRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reservationId: null == reservationId ? _self.reservationId : reservationId // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerPaymentId: null == providerPaymentId ? _self.providerPaymentId : providerPaymentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PixPaymentStatus,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,pixQrPayload: null == pixQrPayload ? _self.pixQrPayload : pixQrPayload // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TicketRecord {

 String get id; String get tenantId; String get reservationId; String get tripId; String get code; TicketStatus get status; String get qrToken; DateTime get issuedAt; String get passengerName; String get passengerCpfMasked; String get seatLabel; String get originCity; String get originState; String get destinationCity; String get destinationState; DateTime get departsAt; DateTime get arrivesAt; String get categoryLabel; String get boardingStopName; int get paidCents;
/// Create a copy of TicketRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketRecordCopyWith<TicketRecord> get copyWith => _$TicketRecordCopyWithImpl<TicketRecord>(this as TicketRecord, _$identity);

  /// Serializes this TicketRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.reservationId, _this.reservationId) || other.reservationId == _this.reservationId)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.qrToken, _this.qrToken) || other.qrToken == _this.qrToken)&&(identical(other.issuedAt, _this.issuedAt) || other.issuedAt == _this.issuedAt)&&(identical(other.passengerName, _this.passengerName) || other.passengerName == _this.passengerName)&&(identical(other.passengerCpfMasked, _this.passengerCpfMasked) || other.passengerCpfMasked == _this.passengerCpfMasked)&&(identical(other.seatLabel, _this.seatLabel) || other.seatLabel == _this.seatLabel)&&(identical(other.originCity, _this.originCity) || other.originCity == _this.originCity)&&(identical(other.originState, _this.originState) || other.originState == _this.originState)&&(identical(other.destinationCity, _this.destinationCity) || other.destinationCity == _this.destinationCity)&&(identical(other.destinationState, _this.destinationState) || other.destinationState == _this.destinationState)&&(identical(other.departsAt, _this.departsAt) || other.departsAt == _this.departsAt)&&(identical(other.arrivesAt, _this.arrivesAt) || other.arrivesAt == _this.arrivesAt)&&(identical(other.categoryLabel, _this.categoryLabel) || other.categoryLabel == _this.categoryLabel)&&(identical(other.boardingStopName, _this.boardingStopName) || other.boardingStopName == _this.boardingStopName)&&(identical(other.paidCents, _this.paidCents) || other.paidCents == _this.paidCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketRecord;
  return Object.hashAll([runtimeType,_this.id,_this.tenantId,_this.reservationId,_this.tripId,_this.code,_this.status,_this.qrToken,_this.issuedAt,_this.passengerName,_this.passengerCpfMasked,_this.seatLabel,_this.originCity,_this.originState,_this.destinationCity,_this.destinationState,_this.departsAt,_this.arrivesAt,_this.categoryLabel,_this.boardingStopName,_this.paidCents]);
}

@override
String toString() {
  final _this = this as TicketRecord;
  return 'TicketRecord(id: ${_this.id}, tenantId: ${_this.tenantId}, reservationId: ${_this.reservationId}, tripId: ${_this.tripId}, code: ${_this.code}, status: ${_this.status}, qrToken: ${_this.qrToken}, issuedAt: ${_this.issuedAt}, passengerName: ${_this.passengerName}, passengerCpfMasked: ${_this.passengerCpfMasked}, seatLabel: ${_this.seatLabel}, originCity: ${_this.originCity}, originState: ${_this.originState}, destinationCity: ${_this.destinationCity}, destinationState: ${_this.destinationState}, departsAt: ${_this.departsAt}, arrivesAt: ${_this.arrivesAt}, categoryLabel: ${_this.categoryLabel}, boardingStopName: ${_this.boardingStopName}, paidCents: ${_this.paidCents})';
}


}

/// @nodoc
abstract mixin class $TicketRecordCopyWith<$Res>  {
  factory $TicketRecordCopyWith(TicketRecord value, $Res Function(TicketRecord) _then) = _$TicketRecordCopyWithImpl;
@useResult
$Res call({
 String id, String tenantId, String reservationId, String tripId, String code, TicketStatus status, String qrToken, DateTime issuedAt, String passengerName, String passengerCpfMasked, String seatLabel, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, String categoryLabel, String boardingStopName, int paidCents
});




}
/// @nodoc
class _$TicketRecordCopyWithImpl<$Res>
    implements $TicketRecordCopyWith<$Res> {
  _$TicketRecordCopyWithImpl(this._self, this._then);

  final TicketRecord _self;
  final $Res Function(TicketRecord) _then;

/// Create a copy of TicketRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? reservationId = null,Object? tripId = null,Object? code = null,Object? status = null,Object? qrToken = null,Object? issuedAt = null,Object? passengerName = null,Object? passengerCpfMasked = null,Object? seatLabel = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? categoryLabel = null,Object? boardingStopName = null,Object? paidCents = null,}) {
  return _then(TicketRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,reservationId: null == reservationId ? _self.reservationId : reservationId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,passengerName: null == passengerName ? _self.passengerName : passengerName // ignore: cast_nullable_to_non_nullable
as String,passengerCpfMasked: null == passengerCpfMasked ? _self.passengerCpfMasked : passengerCpfMasked // ignore: cast_nullable_to_non_nullable
as String,seatLabel: null == seatLabel ? _self.seatLabel : seatLabel // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,boardingStopName: null == boardingStopName ? _self.boardingStopName : boardingStopName // ignore: cast_nullable_to_non_nullable
as String,paidCents: null == paidCents ? _self.paidCents : paidCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketRecord].
extension TicketRecordPatterns on TicketRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketRecord value)  $default,){
final _that = this;
switch (_that) {
case _TicketRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketRecord value)?  $default,){
final _that = this;
switch (_that) {
case _TicketRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tenantId,  String reservationId,  String tripId,  String code,  TicketStatus status,  String qrToken,  DateTime issuedAt,  String passengerName,  String passengerCpfMasked,  String seatLabel,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  String categoryLabel,  String boardingStopName,  int paidCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketRecord() when $default != null:
return $default(_that.id,_that.tenantId,_that.reservationId,_that.tripId,_that.code,_that.status,_that.qrToken,_that.issuedAt,_that.passengerName,_that.passengerCpfMasked,_that.seatLabel,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.categoryLabel,_that.boardingStopName,_that.paidCents);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tenantId,  String reservationId,  String tripId,  String code,  TicketStatus status,  String qrToken,  DateTime issuedAt,  String passengerName,  String passengerCpfMasked,  String seatLabel,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  String categoryLabel,  String boardingStopName,  int paidCents)  $default,) {final _that = this;
switch (_that) {
case _TicketRecord():
return $default(_that.id,_that.tenantId,_that.reservationId,_that.tripId,_that.code,_that.status,_that.qrToken,_that.issuedAt,_that.passengerName,_that.passengerCpfMasked,_that.seatLabel,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.categoryLabel,_that.boardingStopName,_that.paidCents);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tenantId,  String reservationId,  String tripId,  String code,  TicketStatus status,  String qrToken,  DateTime issuedAt,  String passengerName,  String passengerCpfMasked,  String seatLabel,  String originCity,  String originState,  String destinationCity,  String destinationState,  DateTime departsAt,  DateTime arrivesAt,  String categoryLabel,  String boardingStopName,  int paidCents)?  $default,) {final _that = this;
switch (_that) {
case _TicketRecord() when $default != null:
return $default(_that.id,_that.tenantId,_that.reservationId,_that.tripId,_that.code,_that.status,_that.qrToken,_that.issuedAt,_that.passengerName,_that.passengerCpfMasked,_that.seatLabel,_that.originCity,_that.originState,_that.destinationCity,_that.destinationState,_that.departsAt,_that.arrivesAt,_that.categoryLabel,_that.boardingStopName,_that.paidCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketRecord implements TicketRecord {
  const _TicketRecord({required this.id, required this.tenantId, required this.reservationId, required this.tripId, required this.code, required this.status, required this.qrToken, required this.issuedAt, required this.passengerName, required this.passengerCpfMasked, required this.seatLabel, required this.originCity, required this.originState, required this.destinationCity, required this.destinationState, required this.departsAt, required this.arrivesAt, required this.categoryLabel, required this.boardingStopName, required this.paidCents});
  factory _TicketRecord.fromJson(Map<String, dynamic> json) => _$TicketRecordFromJson(json);

@override final  String id;
@override final  String tenantId;
@override final  String reservationId;
@override final  String tripId;
@override final  String code;
@override final  TicketStatus status;
@override final  String qrToken;
@override final  DateTime issuedAt;
@override final  String passengerName;
@override final  String passengerCpfMasked;
@override final  String seatLabel;
@override final  String originCity;
@override final  String originState;
@override final  String destinationCity;
@override final  String destinationState;
@override final  DateTime departsAt;
@override final  DateTime arrivesAt;
@override final  String categoryLabel;
@override final  String boardingStopName;
@override final  int paidCents;

/// Create a copy of TicketRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketRecordCopyWith<_TicketRecord> get copyWith => __$TicketRecordCopyWithImpl<_TicketRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.reservationId, reservationId) || other.reservationId == reservationId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.passengerName, passengerName) || other.passengerName == passengerName)&&(identical(other.passengerCpfMasked, passengerCpfMasked) || other.passengerCpfMasked == passengerCpfMasked)&&(identical(other.seatLabel, seatLabel) || other.seatLabel == seatLabel)&&(identical(other.originCity, originCity) || other.originCity == originCity)&&(identical(other.originState, originState) || other.originState == originState)&&(identical(other.destinationCity, destinationCity) || other.destinationCity == destinationCity)&&(identical(other.destinationState, destinationState) || other.destinationState == destinationState)&&(identical(other.departsAt, departsAt) || other.departsAt == departsAt)&&(identical(other.arrivesAt, arrivesAt) || other.arrivesAt == arrivesAt)&&(identical(other.categoryLabel, categoryLabel) || other.categoryLabel == categoryLabel)&&(identical(other.boardingStopName, boardingStopName) || other.boardingStopName == boardingStopName)&&(identical(other.paidCents, paidCents) || other.paidCents == paidCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,tenantId,reservationId,tripId,code,status,qrToken,issuedAt,passengerName,passengerCpfMasked,seatLabel,originCity,originState,destinationCity,destinationState,departsAt,arrivesAt,categoryLabel,boardingStopName,paidCents]);
}

@override
String toString() {
    return 'TicketRecord(id: $id, tenantId: $tenantId, reservationId: $reservationId, tripId: $tripId, code: $code, status: $status, qrToken: $qrToken, issuedAt: $issuedAt, passengerName: $passengerName, passengerCpfMasked: $passengerCpfMasked, seatLabel: $seatLabel, originCity: $originCity, originState: $originState, destinationCity: $destinationCity, destinationState: $destinationState, departsAt: $departsAt, arrivesAt: $arrivesAt, categoryLabel: $categoryLabel, boardingStopName: $boardingStopName, paidCents: $paidCents)';
}


}

/// @nodoc
abstract mixin class _$TicketRecordCopyWith<$Res> implements $TicketRecordCopyWith<$Res> {
  factory _$TicketRecordCopyWith(_TicketRecord value, $Res Function(_TicketRecord) _then) = __$TicketRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String tenantId, String reservationId, String tripId, String code, TicketStatus status, String qrToken, DateTime issuedAt, String passengerName, String passengerCpfMasked, String seatLabel, String originCity, String originState, String destinationCity, String destinationState, DateTime departsAt, DateTime arrivesAt, String categoryLabel, String boardingStopName, int paidCents
});




}
/// @nodoc
class __$TicketRecordCopyWithImpl<$Res>
    implements _$TicketRecordCopyWith<$Res> {
  __$TicketRecordCopyWithImpl(this._self, this._then);

  final _TicketRecord _self;
  final $Res Function(_TicketRecord) _then;

/// Create a copy of TicketRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? reservationId = null,Object? tripId = null,Object? code = null,Object? status = null,Object? qrToken = null,Object? issuedAt = null,Object? passengerName = null,Object? passengerCpfMasked = null,Object? seatLabel = null,Object? originCity = null,Object? originState = null,Object? destinationCity = null,Object? destinationState = null,Object? departsAt = null,Object? arrivesAt = null,Object? categoryLabel = null,Object? boardingStopName = null,Object? paidCents = null,}) {
  return _then(_TicketRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,reservationId: null == reservationId ? _self.reservationId : reservationId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,passengerName: null == passengerName ? _self.passengerName : passengerName // ignore: cast_nullable_to_non_nullable
as String,passengerCpfMasked: null == passengerCpfMasked ? _self.passengerCpfMasked : passengerCpfMasked // ignore: cast_nullable_to_non_nullable
as String,seatLabel: null == seatLabel ? _self.seatLabel : seatLabel // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,originState: null == originState ? _self.originState : originState // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,destinationState: null == destinationState ? _self.destinationState : destinationState // ignore: cast_nullable_to_non_nullable
as String,departsAt: null == departsAt ? _self.departsAt : departsAt // ignore: cast_nullable_to_non_nullable
as DateTime,arrivesAt: null == arrivesAt ? _self.arrivesAt : arrivesAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,boardingStopName: null == boardingStopName ? _self.boardingStopName : boardingStopName // ignore: cast_nullable_to_non_nullable
as String,paidCents: null == paidCents ? _self.paidCents : paidCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PromoBanner {

 String get id; String get badge; String get title; String get subtitle; String get imageAsset; String get originCity; String get destinationCity;
/// Create a copy of PromoBanner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoBannerCopyWith<PromoBanner> get copyWith => _$PromoBannerCopyWithImpl<PromoBanner>(this as PromoBanner, _$identity);

  /// Serializes this PromoBanner to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PromoBanner;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoBanner&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.badge, _this.badge) || other.badge == _this.badge)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.imageAsset, _this.imageAsset) || other.imageAsset == _this.imageAsset)&&(identical(other.originCity, _this.originCity) || other.originCity == _this.originCity)&&(identical(other.destinationCity, _this.destinationCity) || other.destinationCity == _this.destinationCity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PromoBanner;
  return Object.hash(runtimeType,_this.id,_this.badge,_this.title,_this.subtitle,_this.imageAsset,_this.originCity,_this.destinationCity);
}

@override
String toString() {
  final _this = this as PromoBanner;
  return 'PromoBanner(id: ${_this.id}, badge: ${_this.badge}, title: ${_this.title}, subtitle: ${_this.subtitle}, imageAsset: ${_this.imageAsset}, originCity: ${_this.originCity}, destinationCity: ${_this.destinationCity})';
}


}

/// @nodoc
abstract mixin class $PromoBannerCopyWith<$Res>  {
  factory $PromoBannerCopyWith(PromoBanner value, $Res Function(PromoBanner) _then) = _$PromoBannerCopyWithImpl;
@useResult
$Res call({
 String id, String badge, String title, String subtitle, String imageAsset, String originCity, String destinationCity
});




}
/// @nodoc
class _$PromoBannerCopyWithImpl<$Res>
    implements $PromoBannerCopyWith<$Res> {
  _$PromoBannerCopyWithImpl(this._self, this._then);

  final PromoBanner _self;
  final $Res Function(PromoBanner) _then;

/// Create a copy of PromoBanner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? badge = null,Object? title = null,Object? subtitle = null,Object? imageAsset = null,Object? originCity = null,Object? destinationCity = null,}) {
  return _then(PromoBanner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoBanner].
extension PromoBannerPatterns on PromoBanner {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoBanner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoBanner() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoBanner value)  $default,){
final _that = this;
switch (_that) {
case _PromoBanner():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoBanner value)?  $default,){
final _that = this;
switch (_that) {
case _PromoBanner() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String badge,  String title,  String subtitle,  String imageAsset,  String originCity,  String destinationCity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoBanner() when $default != null:
return $default(_that.id,_that.badge,_that.title,_that.subtitle,_that.imageAsset,_that.originCity,_that.destinationCity);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String badge,  String title,  String subtitle,  String imageAsset,  String originCity,  String destinationCity)  $default,) {final _that = this;
switch (_that) {
case _PromoBanner():
return $default(_that.id,_that.badge,_that.title,_that.subtitle,_that.imageAsset,_that.originCity,_that.destinationCity);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String badge,  String title,  String subtitle,  String imageAsset,  String originCity,  String destinationCity)?  $default,) {final _that = this;
switch (_that) {
case _PromoBanner() when $default != null:
return $default(_that.id,_that.badge,_that.title,_that.subtitle,_that.imageAsset,_that.originCity,_that.destinationCity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoBanner implements PromoBanner {
  const _PromoBanner({required this.id, required this.badge, required this.title, required this.subtitle, required this.imageAsset, required this.originCity, required this.destinationCity});
  factory _PromoBanner.fromJson(Map<String, dynamic> json) => _$PromoBannerFromJson(json);

@override final  String id;
@override final  String badge;
@override final  String title;
@override final  String subtitle;
@override final  String imageAsset;
@override final  String originCity;
@override final  String destinationCity;

/// Create a copy of PromoBanner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoBannerCopyWith<_PromoBanner> get copyWith => __$PromoBannerCopyWithImpl<_PromoBanner>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoBannerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoBanner&&(identical(other.id, id) || other.id == id)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.imageAsset, imageAsset) || other.imageAsset == imageAsset)&&(identical(other.originCity, originCity) || other.originCity == originCity)&&(identical(other.destinationCity, destinationCity) || other.destinationCity == destinationCity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,badge,title,subtitle,imageAsset,originCity,destinationCity);
}

@override
String toString() {
    return 'PromoBanner(id: $id, badge: $badge, title: $title, subtitle: $subtitle, imageAsset: $imageAsset, originCity: $originCity, destinationCity: $destinationCity)';
}


}

/// @nodoc
abstract mixin class _$PromoBannerCopyWith<$Res> implements $PromoBannerCopyWith<$Res> {
  factory _$PromoBannerCopyWith(_PromoBanner value, $Res Function(_PromoBanner) _then) = __$PromoBannerCopyWithImpl;
@override @useResult
$Res call({
 String id, String badge, String title, String subtitle, String imageAsset, String originCity, String destinationCity
});




}
/// @nodoc
class __$PromoBannerCopyWithImpl<$Res>
    implements _$PromoBannerCopyWith<$Res> {
  __$PromoBannerCopyWithImpl(this._self, this._then);

  final _PromoBanner _self;
  final $Res Function(_PromoBanner) _then;

/// Create a copy of PromoBanner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? badge = null,Object? title = null,Object? subtitle = null,Object? imageAsset = null,Object? originCity = null,Object? destinationCity = null,}) {
  return _then(_PromoBanner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,destinationCity: null == destinationCity ? _self.destinationCity : destinationCity // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PopularDestination {

 String get city; String get state; String get originCity; int get startingPriceCents; String get imageAsset;
/// Create a copy of PopularDestination
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PopularDestinationCopyWith<PopularDestination> get copyWith => _$PopularDestinationCopyWithImpl<PopularDestination>(this as PopularDestination, _$identity);

  /// Serializes this PopularDestination to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PopularDestination;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PopularDestination&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.originCity, _this.originCity) || other.originCity == _this.originCity)&&(identical(other.startingPriceCents, _this.startingPriceCents) || other.startingPriceCents == _this.startingPriceCents)&&(identical(other.imageAsset, _this.imageAsset) || other.imageAsset == _this.imageAsset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PopularDestination;
  return Object.hash(runtimeType,_this.city,_this.state,_this.originCity,_this.startingPriceCents,_this.imageAsset);
}

@override
String toString() {
  final _this = this as PopularDestination;
  return 'PopularDestination(city: ${_this.city}, state: ${_this.state}, originCity: ${_this.originCity}, startingPriceCents: ${_this.startingPriceCents}, imageAsset: ${_this.imageAsset})';
}


}

/// @nodoc
abstract mixin class $PopularDestinationCopyWith<$Res>  {
  factory $PopularDestinationCopyWith(PopularDestination value, $Res Function(PopularDestination) _then) = _$PopularDestinationCopyWithImpl;
@useResult
$Res call({
 String city, String state, String originCity, int startingPriceCents, String imageAsset
});




}
/// @nodoc
class _$PopularDestinationCopyWithImpl<$Res>
    implements $PopularDestinationCopyWith<$Res> {
  _$PopularDestinationCopyWithImpl(this._self, this._then);

  final PopularDestination _self;
  final $Res Function(PopularDestination) _then;

/// Create a copy of PopularDestination
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? state = null,Object? originCity = null,Object? startingPriceCents = null,Object? imageAsset = null,}) {
  return _then(PopularDestination(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,startingPriceCents: null == startingPriceCents ? _self.startingPriceCents : startingPriceCents // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PopularDestination].
extension PopularDestinationPatterns on PopularDestination {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PopularDestination value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PopularDestination() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PopularDestination value)  $default,){
final _that = this;
switch (_that) {
case _PopularDestination():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PopularDestination value)?  $default,){
final _that = this;
switch (_that) {
case _PopularDestination() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String city,  String state,  String originCity,  int startingPriceCents,  String imageAsset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PopularDestination() when $default != null:
return $default(_that.city,_that.state,_that.originCity,_that.startingPriceCents,_that.imageAsset);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String city,  String state,  String originCity,  int startingPriceCents,  String imageAsset)  $default,) {final _that = this;
switch (_that) {
case _PopularDestination():
return $default(_that.city,_that.state,_that.originCity,_that.startingPriceCents,_that.imageAsset);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String city,  String state,  String originCity,  int startingPriceCents,  String imageAsset)?  $default,) {final _that = this;
switch (_that) {
case _PopularDestination() when $default != null:
return $default(_that.city,_that.state,_that.originCity,_that.startingPriceCents,_that.imageAsset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PopularDestination implements PopularDestination {
  const _PopularDestination({required this.city, required this.state, required this.originCity, required this.startingPriceCents, required this.imageAsset});
  factory _PopularDestination.fromJson(Map<String, dynamic> json) => _$PopularDestinationFromJson(json);

@override final  String city;
@override final  String state;
@override final  String originCity;
@override final  int startingPriceCents;
@override final  String imageAsset;

/// Create a copy of PopularDestination
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PopularDestinationCopyWith<_PopularDestination> get copyWith => __$PopularDestinationCopyWithImpl<_PopularDestination>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PopularDestinationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PopularDestination&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.originCity, originCity) || other.originCity == originCity)&&(identical(other.startingPriceCents, startingPriceCents) || other.startingPriceCents == startingPriceCents)&&(identical(other.imageAsset, imageAsset) || other.imageAsset == imageAsset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,city,state,originCity,startingPriceCents,imageAsset);
}

@override
String toString() {
    return 'PopularDestination(city: $city, state: $state, originCity: $originCity, startingPriceCents: $startingPriceCents, imageAsset: $imageAsset)';
}


}

/// @nodoc
abstract mixin class _$PopularDestinationCopyWith<$Res> implements $PopularDestinationCopyWith<$Res> {
  factory _$PopularDestinationCopyWith(_PopularDestination value, $Res Function(_PopularDestination) _then) = __$PopularDestinationCopyWithImpl;
@override @useResult
$Res call({
 String city, String state, String originCity, int startingPriceCents, String imageAsset
});




}
/// @nodoc
class __$PopularDestinationCopyWithImpl<$Res>
    implements _$PopularDestinationCopyWith<$Res> {
  __$PopularDestinationCopyWithImpl(this._self, this._then);

  final _PopularDestination _self;
  final $Res Function(_PopularDestination) _then;

/// Create a copy of PopularDestination
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? state = null,Object? originCity = null,Object? startingPriceCents = null,Object? imageAsset = null,}) {
  return _then(_PopularDestination(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,originCity: null == originCity ? _self.originCity : originCity // ignore: cast_nullable_to_non_nullable
as String,startingPriceCents: null == startingPriceCents ? _self.startingPriceCents : startingPriceCents // ignore: cast_nullable_to_non_nullable
as int,imageAsset: null == imageAsset ? _self.imageAsset : imageAsset // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AppNotificationItem {

 String get id; String get title; String get body; DateTime get timestamp; String? get ticketId; bool get isRead;
/// Create a copy of AppNotificationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationItemCopyWith<AppNotificationItem> get copyWith => _$AppNotificationItemCopyWithImpl<AppNotificationItem>(this as AppNotificationItem, _$identity);

  /// Serializes this AppNotificationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppNotificationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotificationItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.ticketId, _this.ticketId) || other.ticketId == _this.ticketId)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppNotificationItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.body,_this.timestamp,_this.ticketId,_this.isRead);
}

@override
String toString() {
  final _this = this as AppNotificationItem;
  return 'AppNotificationItem(id: ${_this.id}, title: ${_this.title}, body: ${_this.body}, timestamp: ${_this.timestamp}, ticketId: ${_this.ticketId}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $AppNotificationItemCopyWith<$Res>  {
  factory $AppNotificationItemCopyWith(AppNotificationItem value, $Res Function(AppNotificationItem) _then) = _$AppNotificationItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String body, DateTime timestamp, String? ticketId, bool isRead
});




}
/// @nodoc
class _$AppNotificationItemCopyWithImpl<$Res>
    implements $AppNotificationItemCopyWith<$Res> {
  _$AppNotificationItemCopyWithImpl(this._self, this._then);

  final AppNotificationItem _self;
  final $Res Function(AppNotificationItem) _then;

/// Create a copy of AppNotificationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? body = null,Object? timestamp = null,Object? ticketId = freezed,Object? isRead = null,}) {
  return _then(AppNotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as String?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppNotificationItem].
extension AppNotificationItemPatterns on AppNotificationItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotificationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotificationItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotificationItem value)  $default,){
final _that = this;
switch (_that) {
case _AppNotificationItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotificationItem value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotificationItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String body,  DateTime timestamp,  String? ticketId,  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotificationItem() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.timestamp,_that.ticketId,_that.isRead);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String body,  DateTime timestamp,  String? ticketId,  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _AppNotificationItem():
return $default(_that.id,_that.title,_that.body,_that.timestamp,_that.ticketId,_that.isRead);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String body,  DateTime timestamp,  String? ticketId,  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _AppNotificationItem() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.timestamp,_that.ticketId,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppNotificationItem implements AppNotificationItem {
  const _AppNotificationItem({required this.id, required this.title, required this.body, required this.timestamp, this.ticketId, this.isRead = false});
  factory _AppNotificationItem.fromJson(Map<String, dynamic> json) => _$AppNotificationItemFromJson(json);

@override final  String id;
@override final  String title;
@override final  String body;
@override final  DateTime timestamp;
@override final  String? ticketId;
@override@JsonKey() final  bool isRead;

/// Create a copy of AppNotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationItemCopyWith<_AppNotificationItem> get copyWith => __$AppNotificationItemCopyWithImpl<_AppNotificationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppNotificationItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotificationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.ticketId, ticketId) || other.ticketId == ticketId)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,body,timestamp,ticketId,isRead);
}

@override
String toString() {
    return 'AppNotificationItem(id: $id, title: $title, body: $body, timestamp: $timestamp, ticketId: $ticketId, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationItemCopyWith<$Res> implements $AppNotificationItemCopyWith<$Res> {
  factory _$AppNotificationItemCopyWith(_AppNotificationItem value, $Res Function(_AppNotificationItem) _then) = __$AppNotificationItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String body, DateTime timestamp, String? ticketId, bool isRead
});




}
/// @nodoc
class __$AppNotificationItemCopyWithImpl<$Res>
    implements _$AppNotificationItemCopyWith<$Res> {
  __$AppNotificationItemCopyWithImpl(this._self, this._then);

  final _AppNotificationItem _self;
  final $Res Function(_AppNotificationItem) _then;

/// Create a copy of AppNotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? body = null,Object? timestamp = null,Object? ticketId = freezed,Object? isRead = null,}) {
  return _then(_AppNotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as String?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
