//// Doc comment: timestamp_to_string
////
//// Converts a timestamp that is always present to its RFC 3339 string.

import dream_json/json_encoders.{timestamp_to_string}
import gleam/time/timestamp.{from_unix_seconds}

pub fn launch_time() -> String {
  from_unix_seconds(1_700_000_000)
  |> timestamp_to_string()
}
