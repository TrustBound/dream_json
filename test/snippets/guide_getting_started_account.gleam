//// Guide: Getting started, steps 2 and 3
////
//// Turns an account record with optional fields and timestamps into the
//// JSON body of an API response.

import dream_json/json_encoders.{
  optional_bool, optional_float, optional_int, optional_string,
  timestamp_to_string,
} as encoders
import gleam/json.{type Json, array, int, nullable, object, string, to_string}
import gleam/option.{type Option, None, Some}
import gleam/time/timestamp.{
  type Timestamp, from_unix_seconds, from_unix_seconds_and_nanoseconds,
}

pub type Account {
  Account(
    id: Int,
    name: String,
    nickname: Option(String),
    age: Option(Int),
    rating: Option(Float),
    newsletter: Option(Bool),
    tags: Option(List(String)),
    created_at: Timestamp,
    last_login_at: Option(Timestamp),
  )
}

pub fn account_to_json(account: Account) -> Json {
  object([
    #("id", int(account.id)),
    #("name", string(account.name)),
    #("nickname", optional_string(account.nickname)),
    #("age", optional_int(account.age)),
    #("rating", optional_float(account.rating)),
    #("newsletter", optional_bool(account.newsletter)),
    #("tags", nullable(account.tags, array(_, string))),
    #("created_at", string(timestamp_to_string(account.created_at))),
    #("last_login_at", encoders.timestamp(account.last_login_at)),
  ])
}

pub fn accounts_body(accounts: List(Account)) -> String {
  object([#("accounts", array(accounts, account_to_json))])
  |> to_string()
}

pub fn example_accounts() -> List(Account) {
  [
    Account(
      id: 1,
      name: "Alice",
      nickname: Some("Al"),
      age: Some(36),
      rating: Some(4.5),
      newsletter: Some(True),
      tags: Some(["admin", "beta"]),
      created_at: from_unix_seconds(1_700_000_000),
      last_login_at: Some(from_unix_seconds_and_nanoseconds(
        1_700_086_400,
        250_000_000,
      )),
    ),
    Account(
      id: 2,
      name: "Bob",
      nickname: None,
      age: None,
      rating: None,
      newsletter: None,
      tags: None,
      created_at: from_unix_seconds(1_700_003_600),
      last_login_at: None,
    ),
  ]
}
