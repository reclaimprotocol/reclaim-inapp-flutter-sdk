//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationEventRecord {
  /// Returns a new [VerificationEventRecord] instance.
  VerificationEventRecord({
    required this.id,
    required this.sessionId,
    required this.event,
    this.eventData = const Optional.present(const {}),
    required this.organizationId,
    required this.verificationClientId,
    this.providerId = const Optional.absent(),
    this.resolvedVersion = const Optional.absent(),
    this.providerOrdinal = const Optional.absent(),
    required this.occurredAt,
    required this.receivedAt,
    required this.createdAt,
  });

  final int id;

  final String sessionId;

  final VerificationEvent event;

  final Optional<Map<String, Object>?> eventData;

  final String organizationId;

  final String verificationClientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> providerId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> resolvedVersion;

  /// Minimum value: 0
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> providerOrdinal;

  final DateTime occurredAt;

  final DateTime receivedAt;

  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationEventRecord &&
          other.id == id &&
          other.sessionId == sessionId &&
          other.event == event &&
          _deepEquality.equals(other.eventData, eventData) &&
          other.organizationId == organizationId &&
          other.verificationClientId == verificationClientId &&
          other.providerId == providerId &&
          other.resolvedVersion == resolvedVersion &&
          other.providerOrdinal == providerOrdinal &&
          other.occurredAt == occurredAt &&
          other.receivedAt == receivedAt &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) +
      (sessionId.hashCode) +
      (event.hashCode) +
      (eventData.hashCode) +
      (organizationId.hashCode) +
      (verificationClientId.hashCode) +
      (providerId == null ? 0 : providerId!.hashCode) +
      (resolvedVersion == null ? 0 : resolvedVersion!.hashCode) +
      (providerOrdinal == null ? 0 : providerOrdinal!.hashCode) +
      (occurredAt.hashCode) +
      (receivedAt.hashCode) +
      (createdAt.hashCode);

  @override
  String toString() =>
      'VerificationEventRecord[id=$id, sessionId=$sessionId, event=$event, eventData=$eventData, organizationId=$organizationId, verificationClientId=$verificationClientId, providerId=$providerId, resolvedVersion=$resolvedVersion, providerOrdinal=$providerOrdinal, occurredAt=$occurredAt, receivedAt=$receivedAt, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'sessionId'] = this.sessionId;
    json[r'event'] = this.event;
    if (this.eventData.isPresent) {
      final value = this.eventData.value;
      json[r'eventData'] = value;
    }
    json[r'organizationId'] = this.organizationId;
    json[r'verificationClientId'] = this.verificationClientId;
    if (this.providerId.isPresent) {
      final value = this.providerId.value;
      json[r'providerId'] = value;
    }
    if (this.resolvedVersion.isPresent) {
      final value = this.resolvedVersion.value;
      json[r'resolvedVersion'] = value;
    }
    if (this.providerOrdinal.isPresent) {
      final value = this.providerOrdinal.value;
      json[r'providerOrdinal'] = value;
    }
    json[r'occurredAt'] = this.occurredAt.toUtc().toIso8601String();
    json[r'receivedAt'] = this.receivedAt.toUtc().toIso8601String();
    json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Clones this instance of [VerificationEventRecord] and returns a new one where some of the
  /// properties have changed.
  VerificationEventRecord copyWith({
    int? id,
    String? sessionId,
    VerificationEvent? event,
    Optional<Map<String, Object>?>? eventData,
    String? organizationId,
    String? verificationClientId,
    Optional<String?>? providerId,
    Optional<String?>? resolvedVersion,
    Optional<int?>? providerOrdinal,
    DateTime? occurredAt,
    DateTime? receivedAt,
    DateTime? createdAt,
  }) =>
      VerificationEventRecord(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        event: event ?? this.event,
        eventData: eventData ?? this.eventData,
        organizationId: organizationId ?? this.organizationId,
        verificationClientId: verificationClientId ?? this.verificationClientId,
        providerId: providerId ?? this.providerId,
        resolvedVersion: resolvedVersion ?? this.resolvedVersion,
        providerOrdinal: providerOrdinal ?? this.providerOrdinal,
        occurredAt: occurredAt ?? this.occurredAt,
        receivedAt: receivedAt ?? this.receivedAt,
        createdAt: createdAt ?? this.createdAt,
      );

  /// Returns a new [VerificationEventRecord] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationEventRecord? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "VerificationEventRecord[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "VerificationEventRecord[id]" has a null value in JSON.');
        assert(
            json.containsKey(r'sessionId'), 'Required key "VerificationEventRecord[sessionId]" is missing from JSON.');
        assert(
            json[r'sessionId'] != null, 'Required key "VerificationEventRecord[sessionId]" has a null value in JSON.');
        assert(json.containsKey(r'event'), 'Required key "VerificationEventRecord[event]" is missing from JSON.');
        assert(json[r'event'] != null, 'Required key "VerificationEventRecord[event]" has a null value in JSON.');
        assert(json.containsKey(r'organizationId'),
            'Required key "VerificationEventRecord[organizationId]" is missing from JSON.');
        assert(json[r'organizationId'] != null,
            'Required key "VerificationEventRecord[organizationId]" has a null value in JSON.');
        assert(json.containsKey(r'verificationClientId'),
            'Required key "VerificationEventRecord[verificationClientId]" is missing from JSON.');
        assert(json[r'verificationClientId'] != null,
            'Required key "VerificationEventRecord[verificationClientId]" has a null value in JSON.');
        assert(json.containsKey(r'occurredAt'),
            'Required key "VerificationEventRecord[occurredAt]" is missing from JSON.');
        assert(json[r'occurredAt'] != null,
            'Required key "VerificationEventRecord[occurredAt]" has a null value in JSON.');
        assert(json.containsKey(r'receivedAt'),
            'Required key "VerificationEventRecord[receivedAt]" is missing from JSON.');
        assert(json[r'receivedAt'] != null,
            'Required key "VerificationEventRecord[receivedAt]" has a null value in JSON.');
        assert(
            json.containsKey(r'createdAt'), 'Required key "VerificationEventRecord[createdAt]" is missing from JSON.');
        assert(
            json[r'createdAt'] != null, 'Required key "VerificationEventRecord[createdAt]" has a null value in JSON.');
        return true;
      }());

      return VerificationEventRecord(
        id: mapValueOfType<int>(json, r'id')!,
        sessionId: mapValueOfType<String>(json, r'sessionId')!,
        event: VerificationEvent.fromJson(json[r'event'])!,
        eventData: json.containsKey(r'eventData')
            ? Optional.present(mapCastOfType<String, Object>(json, r'eventData'))
            : const Optional.absent(),
        organizationId: mapValueOfType<String>(json, r'organizationId')!,
        verificationClientId: mapValueOfType<String>(json, r'verificationClientId')!,
        providerId: json.containsKey(r'providerId')
            ? Optional.present(mapValueOfType<String>(json, r'providerId'))
            : const Optional.absent(),
        resolvedVersion: json.containsKey(r'resolvedVersion')
            ? Optional.present(mapValueOfType<String>(json, r'resolvedVersion'))
            : const Optional.absent(),
        providerOrdinal: json.containsKey(r'providerOrdinal')
            ? Optional.present(json[r'providerOrdinal'] == null ? null : int.parse('${json[r'providerOrdinal']}'))
            : const Optional.absent(),
        occurredAt: mapDateTime(json, r'occurredAt', r'')!,
        receivedAt: mapDateTime(json, r'receivedAt', r'')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<VerificationEventRecord> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationEventRecord>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationEventRecord.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationEventRecord> mapFromJson(dynamic json) {
    final map = <String, VerificationEventRecord>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationEventRecord.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationEventRecord-objects as value to a dart map
  static Map<String, List<VerificationEventRecord>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationEventRecord>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationEventRecord.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'sessionId',
    'event',
    'organizationId',
    'verificationClientId',
    'occurredAt',
    'receivedAt',
    'createdAt',
  };
}
