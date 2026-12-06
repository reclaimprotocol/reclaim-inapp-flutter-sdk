//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library reclaim_builder_bridge_api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';
part 'optional.dart';

part 'api/verification_clients_api.dart';

part 'model/claimant_browser.dart';
part 'model/claimant_details_request.dart';
part 'model/claimant_details_request_network.dart';
part 'model/claimant_dimensions.dart';
part 'model/claimant_user_agent_data.dart';
part 'model/problem.dart';
part 'model/reclaim_request_proof.dart';
part 'model/reclaim_request_proof_claim_data.dart';
part 'model/reclaim_request_proof_witnesses_inner.dart';
part 'model/reclaim_request_proof_witnesses_inner_claim_attestation.dart';
part 'model/report_event_request.dart';
part 'model/resolve_verification_runtime_config_request.dart';
part 'model/submit_verification_client_result202_response.dart';
part 'model/submit_verification_client_result_request.dart';
part 'model/submit_verification_client_result_request_problem.dart';
part 'model/submit_verification_client_result_request_problem_all_of_proofs_inner.dart';
part 'model/user_agent_brand_version.dart';
part 'model/verification_client_provider_result.dart';
part 'model/verification_client_request_result.dart';
part 'model/verification_event.dart';
part 'model/verification_event_record.dart';
part 'model/verification_feature_flag_evaluation.dart';
part 'model/verification_runtime_config.dart';
part 'model/verification_runtime_config_inputs.dart';

/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
