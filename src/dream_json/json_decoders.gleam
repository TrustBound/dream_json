//// Compose field and timestamp decoders with gleam/dynamic/decode.
//// Select field presence independently of the value's type. Pass the
//// resulting decoder to gleam/json.parse or use it inside a larger decoder.
//// Decode errors retain the original field path.

import gleam/dynamic/decode.{
  type Decoder, failure, field, map, optional, optional_field, string, success,
  then,
}
import gleam/option.{type Option, None, Some}
import gleam/time/timestamp.{type Timestamp, parse_rfc3339, unix_epoch}

/// The three possible states of a field in a partial update.
/// The application decides what action each state permits.
pub type Patch(value) {
  /// The object omitted the key.
  Missing
  /// The key was present with a JSON null.
  Null
  /// The key was present with a decoded, non-null value.
  Value(value)
}

/// Read an RFC 3339 timestamp using gleam_time. Preserve the instant
/// represented by the offset. The matching encoder writes UTC.
///
/// ### Decode a time interval <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/time_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_json/json_decoders.{optional_timestamp_decoder, timestamp_decoder}
/// import gleam/dynamic/decode.{type Decoder, field, success}
/// import gleam/option.{type Option}
/// import gleam/time/timestamp.{type Timestamp}
///
/// pub fn period_decoder() -> Decoder(#(Timestamp, Option(Timestamp))) {
///   use start <- field("start", timestamp_decoder())
///   use end <- field("end", optional_timestamp_decoder())
///   success(#(start, end))
/// }
/// ```
pub fn timestamp_decoder() -> Decoder(Timestamp) {
  then(string, parse_timestamp)
}

/// Decode null as None and a valid timestamp as Some. An invalid value
/// remains a decoding error. Use field to require the key.
///
/// ### Decode a time interval <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/time_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_json/json_decoders.{optional_timestamp_decoder, timestamp_decoder}
/// import gleam/dynamic/decode.{type Decoder, field, success}
/// import gleam/option.{type Option}
/// import gleam/time/timestamp.{type Timestamp}
///
/// pub fn period_decoder() -> Decoder(#(Timestamp, Option(Timestamp))) {
///   use start <- field("start", timestamp_decoder())
///   use end <- field("end", optional_timestamp_decoder())
///   success(#(start, end))
/// }
/// ```
pub fn optional_timestamp_decoder() -> Decoder(Option(Timestamp)) {
  optional(timestamp_decoder())
}

/// Bind None only when the key is missing. A present value, including
/// null, must pass the supplied decoder. Use with Gleam's use syntax.
///
/// ### Decode a partial update <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/field_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_json/json_decoders.{
///   type Patch, nullable_field_decoder, optional_field_decoder,
///   patch_field_decoder,
/// }
/// import gleam/dynamic/decode.{type Decoder, int, string, success}
/// import gleam/option.{type Option}
///
/// pub fn profile_decoder() -> Decoder(
///   #(Option(Int), Option(String), Patch(String)),
/// ) {
///   use count <- optional_field_decoder("count", int)
///   use alias <- nullable_field_decoder("alias", string)
///   use note <- patch_field_decoder("note", string)
///   success(#(count, alias, note))
/// }
/// ```
pub fn optional_field_decoder(
  key: String,
  inner: Decoder(value),
  next: fn(Option(value)) -> Decoder(output),
) -> Decoder(output) {
  optional_field(key, None, map(inner, Some), next)
}

/// Require the key. Bind None for explicit null and Some for a decoded value.
///
/// ### Decode a partial update <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/field_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_json/json_decoders.{
///   type Patch, nullable_field_decoder, optional_field_decoder,
///   patch_field_decoder,
/// }
/// import gleam/dynamic/decode.{type Decoder, int, string, success}
/// import gleam/option.{type Option}
///
/// pub fn profile_decoder() -> Decoder(
///   #(Option(Int), Option(String), Patch(String)),
/// ) {
///   use count <- optional_field_decoder("count", int)
///   use alias <- nullable_field_decoder("alias", string)
///   use note <- patch_field_decoder("note", string)
///   success(#(count, alias, note))
/// }
/// ```
pub fn nullable_field_decoder(
  key: String,
  inner: Decoder(value),
  next: fn(Option(value)) -> Decoder(output),
) -> Decoder(output) {
  field(key, optional(inner), next)
}

/// Distinguish omission, explicit null and a supplied value. Invalid input
/// fails at the field path and never becomes a deletion.
///
/// ### Decode a partial update <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/field_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_json/json_decoders.{
///   type Patch, nullable_field_decoder, optional_field_decoder,
///   patch_field_decoder,
/// }
/// import gleam/dynamic/decode.{type Decoder, int, string, success}
/// import gleam/option.{type Option}
///
/// pub fn profile_decoder() -> Decoder(
///   #(Option(Int), Option(String), Patch(String)),
/// ) {
///   use count <- optional_field_decoder("count", int)
///   use alias <- nullable_field_decoder("alias", string)
///   use note <- patch_field_decoder("note", string)
///   success(#(count, alias, note))
/// }
/// ```
pub fn patch_field_decoder(
  key: String,
  inner: Decoder(value),
  next: fn(Patch(value)) -> Decoder(output),
) -> Decoder(output) {
  optional_field(key, Missing, map(optional(inner), option_to_patch), next)
}

fn option_to_patch(value: Option(value)) -> Patch(value) {
  case value {
    None -> Null
    Some(item) -> Value(item)
  }
}

fn parse_timestamp(text: String) -> Decoder(Timestamp) {
  case parse_rfc3339(text) {
    Ok(instant) -> success(instant)
    // Gleam requires a placeholder to accumulate errors. It never escapes
    // a failed decode and does not supply a missing timestamp.
    Error(Nil) -> failure(unix_epoch, expected: "Timestamp")
  }
}
