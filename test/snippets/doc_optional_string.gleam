//// Doc comment: optional_string
////
//// Encodes a missing string as null and a present string as a JSON string.

import dream_json/json_encoders.{optional_string}
import gleam/json.{object, string, to_string}
import gleam/option.{None, Some}

pub fn name_json() -> String {
  object([
    #("name", string("Alice")),
    #("middle_name", optional_string(None)),
    #("nickname", optional_string(Some("Al"))),
  ])
  |> to_string()
}
