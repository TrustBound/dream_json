//// Doc comment: optional_bool
////
//// Encodes a missing boolean as null and a present boolean as a JSON boolean.

import dream_json/json_encoders.{optional_bool}
import gleam/json.{object, to_string}
import gleam/option.{None, Some}

pub fn flags_json() -> String {
  object([
    #("is_active", optional_bool(Some(True))),
    #("is_verified", optional_bool(None)),
  ])
  |> to_string()
}
