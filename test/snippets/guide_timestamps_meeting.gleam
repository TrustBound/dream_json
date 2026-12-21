//// Guide: Send timestamps and read them back, steps 1 to 4
////
//// Writes a meeting with a required and an optional timestamp as JSON, and
//// reads it back with a decoder that parses RFC 3339 strings.

import dream_json/json_encoders.{timestamp_to_string} as encoders
import gleam/dynamic/decode.{
  type Decoder, failure, field, optional, optional_field, success, then,
}
import gleam/json.{UnableToDecode, object, parse, to_string}
import gleam/list.{map}
import gleam/option.{type Option, None}
import gleam/result.{map_error}
import gleam/string.{join}
import gleam/time/timestamp.{type Timestamp, parse_rfc3339, unix_epoch}

pub type Meeting {
  Meeting(title: String, starts_at: Timestamp, ends_at: Option(Timestamp))
}

pub fn meeting_to_json(meeting: Meeting) -> String {
  object([
    #("title", json.string(meeting.title)),
    #("starts_at", json.string(timestamp_to_string(meeting.starts_at))),
    #("ends_at", encoders.timestamp(meeting.ends_at)),
  ])
  |> to_string()
}

pub fn timestamp_decoder() -> Decoder(Timestamp) {
  use text <- then(decode.string)
  case parse_rfc3339(text) {
    Ok(time) -> success(time)
    Error(Nil) -> failure(unix_epoch, "Timestamp")
  }
}

pub fn meeting_decoder() -> Decoder(Meeting) {
  use title <- field("title", decode.string)
  use starts_at <- field("starts_at", timestamp_decoder())
  use ends_at <- optional_field("ends_at", None, optional(timestamp_decoder()))
  success(Meeting(title:, starts_at:, ends_at:))
}

pub fn read_meeting(body: String) -> Result(Meeting, String) {
  parse(body, meeting_decoder())
  |> map_error(describe_error)
}

fn describe_error(error: json.DecodeError) -> String {
  case error {
    UnableToDecode(errors) -> map(errors, describe_field_error) |> join(", ")
    _ -> "the body is not valid JSON"
  }
}

fn describe_field_error(error: decode.DecodeError) -> String {
  join(error.path, ".")
  <> ": expected "
  <> error.expected
  <> ", found "
  <> error.found
}
