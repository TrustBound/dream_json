import dream_json/json_decoders.{optional_timestamp_decoder, timestamp_decoder}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/option.{type Option}
import gleam/time/timestamp.{type Timestamp}

pub fn period_decoder() -> Decoder(#(Timestamp, Option(Timestamp))) {
  use start <- field("start", timestamp_decoder())
  use end <- field("end", optional_timestamp_decoder())
  success(#(start, end))
}
