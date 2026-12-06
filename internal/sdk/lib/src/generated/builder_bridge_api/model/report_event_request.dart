//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ReportEventRequest {
  /// Returns a new [ReportEventRequest] instance.
  ReportEventRequest({
    required this.event,
    this.occurredAt = const Optional.absent(),
    this.eventData = const Optional.present(const {}),
  });

  final VerificationEvent event;

  /// Client-observed event time. Omit it when the client cannot provide a trustworthy timestamp; the Builder then uses receive time.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<DateTime?> occurredAt;

  /// Extra detail (for example, `claimantClientId`, or `requestId` for request-level events).
  final Optional<Map<String, Object>?> eventData;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportEventRequest &&
          other.event == event &&
          other.occurredAt == occurredAt &&
          _deepEquality.equals(other.eventData, eventData);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (event.hashCode) + (occurredAt == null ? 0 : occurredAt!.hashCode) + (eventData.hashCode);

  @override
  String toString() => 'ReportEventRequest[event=$event, occurredAt=$occurredAt, eventData=$eventData]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'event'] = this.event;
    if (this.occurredAt.isPresent) {
      final value = this.occurredAt.value;
      json[r'occurredAt'] = value == null ? null : value.toUtc().toIso8601String();
    }
    if (this.eventData.isPresent) {
      final value = this.eventData.value;
      json[r'eventData'] = value;
    }
    return json;
  }

  /// Clones this instance of [ReportEventRequest] and returns a new one where some of the
  /// properties have changed.
  ReportEventRequest copyWith({
    VerificationEvent? event,
    Optional<DateTime?>? occurredAt,
    Optional<Map<String, Object>?>? eventData,
  }) =>
      ReportEventRequest(
        event: event ?? this.event,
        occurredAt: occurredAt ?? this.occurredAt,
        eventData: eventData ?? this.eventData,
      );

  /// Returns a new [ReportEventRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportEventRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'event'), 'Required key "ReportEventRequest[event]" is missing from JSON.');
        assert(json[r'event'] != null, 'Required key "ReportEventRequest[event]" has a null value in JSON.');
        return true;
      }());

      return ReportEventRequest(
        event: VerificationEvent.fromJson(json[r'event'])!,
        occurredAt: json.containsKey(r'occurredAt')
            ? Optional.present(mapDateTime(json, r'occurredAt', r''))
            : const Optional.absent(),
        eventData: json.containsKey(r'eventData')
            ? Optional.present(mapCastOfType<String, Object>(json, r'eventData'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ReportEventRequest> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReportEventRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportEventRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportEventRequest> mapFromJson(dynamic json) {
    final map = <String, ReportEventRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportEventRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportEventRequest-objects as value to a dart map
  static Map<String, List<ReportEventRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReportEventRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportEventRequest.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'event',
  };
}
