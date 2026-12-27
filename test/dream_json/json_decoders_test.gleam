//// Field presence, nullability and timestamp decoding through gleam/json.

import dream_json/json_decoders.{
  Missing, Null, Value, optional_timestamp_decoder, timestamp_decoder,
}
import dream_json/json_encoders.{timestamp_to_string}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/dynamic/decode.{DecodeError, at}
import gleam/json.{UnableToDecode, parse}
import gleam/list.{map}
import gleam/option.{None, Some}
import gleam/time/timestamp.{unix_epoch}
import snippets/field_decoders.{profile_decoder}
import snippets/time_decoders.{period_decoder}

pub fn tests() -> TestSuite {
  describe("JSON decoders", [
    it("preserve omitted fields and a required null", fn() {
      // Arrange
      let body = "{\"alias\":null}"
      // Act
      let actual = parse(body, profile_decoder())
      // Assert
      actual
      |> should
      |> be_equal(Ok(#(None, None, Missing)))
      |> or_fail_with("Keep omitted fields missing")
    }),
    it("keep zero and empty strings while recognizing explicit null", fn() {
      // Arrange
      let body = "{\"count\":0,\"alias\":\"\",\"note\":null}"
      // Act
      let actual = parse(body, profile_decoder())
      // Assert
      actual
      |> should
      |> be_equal(Ok(#(Some(0), Some(""), Null)))
      |> or_fail_with("Do not turn zero or empty strings into deletions")
    }),
    it("retain an explicit replacement", fn() {
      // Arrange
      let body = "{\"alias\":null,\"note\":\"write\"}"
      // Act
      let actual = parse(body, profile_decoder())
      // Assert
      actual
      |> should
      |> be_equal(Ok(#(None, None, Value("write"))))
      |> or_fail_with("Preserve the supplied value")
    }),
    it("report every malformed input with its full nested path", fn() {
      // Arrange
      let body = "{\"user\":{\"count\":null,\"note\":7}}"
      // Act
      let assert Error(UnableToDecode(errors)) =
        parse(body, at(["user"], profile_decoder()))
      // Assert
      map(errors, get_path)
      |> should
      |> be_equal([["user", "count"], ["user", "alias"], ["user", "note"]])
      |> or_fail_with(
        "Reject explicit null for integers, missing required fields and invalid replacements",
      )
    }),
    it("normalize offsets and preserve fractional seconds", fn() {
      // Arrange
      let body =
        "{\"start\":\"1970-01-01T01:00:00+01:00\",\"end\":\"1970-01-01T00:00:00.123456789Z\"}"
      // Act
      let assert Ok(#(start, Some(end))) = parse(body, period_decoder())
      // Assert
      #(start, timestamp_to_string(end))
      |> should
      |> be_equal(#(unix_epoch, "1970-01-01T00:00:00.123456789Z"))
      |> or_fail_with("Preserve the instant")
    }),
    it("accept null for an optional timestamp", fn() {
      // Arrange
      let body = "null"
      // Act
      let actual = parse(body, optional_timestamp_decoder())
      // Assert
      actual
      |> should
      |> be_equal(Ok(None))
      |> or_fail_with("A nullable timestamp can be null")
    }),
    it("reject malformed timestamps even when nullable", fn() {
      // Arrange
      let body = "{\"end\":\"yesterday\"}"
      // Act
      let actual = parse(body, at(["end"], optional_timestamp_decoder()))
      // Assert
      actual
      |> should
      |> be_equal(
        Error(UnableToDecode([DecodeError("Timestamp", "String", ["end"])])),
      )
      |> or_fail_with("Keep the field error")
    }),
    it("retain the string type error for non-text timestamps", fn() {
      // Arrange
      let body = "42"
      // Act
      let actual = parse(body, timestamp_decoder())
      // Assert
      actual
      |> should
      |> be_equal(Error(UnableToDecode([DecodeError("String", "Int", [])])))
      |> or_fail_with("Do not coerce numbers")
    }),
  ])
}

fn get_path(error: decode.DecodeError) {
  error.path
}
