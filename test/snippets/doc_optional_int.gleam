//// Doc comment: optional_int
////
//// Encodes a missing integer as null and a present integer as a JSON number.

import dream_json/json_encoders.{optional_int}
import gleam/json.{int, object, to_string}
import gleam/option.{None, Some}

pub fn account_json() -> String {
  object([
    #("user_id", int(123)),
    #("parent_id", optional_int(None)),
    #("age", optional_int(Some(30))),
  ])
  |> to_string()
}
