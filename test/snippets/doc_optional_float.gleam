//// Doc comment: optional_float
////
//// Encodes a missing float as null and a present float as a JSON number.

import dream_json/json_encoders.{optional_float}
import gleam/json.{object, to_string}
import gleam/option.{None, Some}

pub fn price_json() -> String {
  object([
    #("price", optional_float(Some(19.99))),
    #("discount", optional_float(None)),
  ])
  |> to_string()
}
