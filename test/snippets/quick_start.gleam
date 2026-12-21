//// README: Quick Start
////
//// Builds a user object with optional fields and a timestamp.

import dream_json/json_encoders.{optional_int, optional_string} as encoders
import gleam/json.{object, string, to_string}
import gleam/option.{None, Some}
import gleam/time/timestamp.{type Timestamp}

pub fn user_json(created_at: Timestamp) -> String {
  object([
    #("name", string("Alice")),
    #("email", optional_string(Some("alice@example.com"))),
    // Encodes as null
    #("age", optional_int(None)),
    #("created_at", encoders.timestamp(Some(created_at))),
  ])
  |> to_string()
}
