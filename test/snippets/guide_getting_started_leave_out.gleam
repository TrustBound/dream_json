//// Guide: Getting started, step 4
////
//// Builds a JSON object that leaves out each field that is None, for an API
//// that reads a missing key and a null key differently.

import gleam/json.{type Json, int, object, string, to_string}
import gleam/list.{filter_map}
import gleam/option.{type Option, to_result}
import gleam/result

pub fn object_without_nones(fields: List(#(String, Option(Json)))) -> Json {
  fields
  |> filter_map(present_field)
  |> object()
}

pub fn profile_update_json(
  nickname: Option(String),
  age: Option(Int),
) -> String {
  object_without_nones([
    #("nickname", option.map(nickname, string)),
    #("age", option.map(age, int)),
  ])
  |> to_string()
}

fn present_field(
  field: #(String, Option(Json)),
) -> Result(#(String, Json), Nil) {
  let #(name, value) = field
  to_result(value, Nil)
  |> result.map(fn(encoded) { #(name, encoded) })
}
