<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>Encode and decode optional fields, partial updates and RFC 3339 timestamps in Gleam.</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream_json"><img src="https://img.shields.io/hexpm/v/dream_json" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream_json/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream_json?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream_json"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream_json/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/TrustBound/dream_json/badges/coverage.json" alt="Coverage"></a>
  <a href="https://github.com/TrustBound/dream_json/blob/main/LICENSE.md"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

## What is Dream JSON?

Dream JSON extends `gleam/json` with encoders for optional values and decoders that preserve what a sender supplied. Read timestamps as instants and write them in UTC. Distinguish a missing field from an explicit null when an update must leave existing data intact.

## Features

### Decoding

Use [the decoding guide](https://github.com/TrustBound/dream_json/blob/main/docs/guides/decoding.md) to choose a field decoder. Each works with `gleam/dynamic/decode` and preserves the path to invalid input.

### Optional values

An `Option` goes to JSON in one call. [Read more](https://github.com/TrustBound/dream_json/blob/main/docs/guides/getting-started.md#which-encoder-for-which-field).

| Feature                 | What you get                                                            |
| ----------------------- | ----------------------------------------------------------------------- |
| 🔤 **Optional string**  | `optional_string`: a JSON string for `Some`, `null` for `None`          |
| 🔢 **Optional numbers** | `optional_int` and `optional_float`; a whole `Float` keeps its fraction |
| ✔️ **Optional bool**     | `optional_bool`: `true` or `false` for `Some`, `null` for `None`        |

### Timestamps

One string for each time, in UTC. [Read more](https://github.com/TrustBound/dream_json/blob/main/docs/guides/timestamps.md#what-the-string-looks-like).

| Feature                   | What you get                                                                |
| ------------------------- | --------------------------------------------------------------------------- |
| 🕒 **Optional timestamp** | `timestamp`: an RFC 3339 string in UTC for `Some`, `null` for `None`        |
| 🔗 **Timestamp string**   | `timestamp_to_string`: the same string for a timestamp that is always there |
| 🧮 **Exact fractions**    | Up to nine digits of a second, with trailing zeros removed                  |

### Leave a field out

For APIs that read a missing key and a `null` key differently. [Read more](https://github.com/TrustBound/dream_json/blob/main/docs/guides/getting-started.md#step-4-leave-a-field-out-instead-of-null).

| Feature                      | What you get                                                               |
| ---------------------------- | -------------------------------------------------------------------------- |
| ✂️ **Drop the Nones**         | Build the list of fields yourself and keep only the ones that have a value |
| 📦 **Works with gleam_json** | Every encoder returns a `Json` value, so it sits inside any `json.object`  |

## A Quick Example

### Build a user object <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/quick_start.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/docs/guides/getting-started.md#build-a-user-object-"><img align="right" alt="Guide: Getting started: turn a record into a JSON response" title="Guide: Getting started: turn a record into a JSON response" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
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
```

**Run this:** `user_json(created_at)` → a JSON string with the name, the email, `"age":null` and `created_at` as an RFC 3339 string.

## Installation

```sh
gleam add dream_json
```

## Guides

- [Decode fields and partial updates](https://github.com/TrustBound/dream_json/blob/main/docs/guides/decoding.md)
- [Getting started: turn a record into a JSON response](https://github.com/TrustBound/dream_json/blob/main/docs/guides/getting-started.md): install the package, write an encoder for a record with optional fields and timestamps, build a response body and test it
- [Send timestamps and read them back](https://github.com/TrustBound/dream_json/blob/main/docs/guides/timestamps.md): the exact RFC 3339 string for each timestamp, a decoder that reads it back, and what to do with bad input
- [API reference](https://hexdocs.pm/dream_json): every module and function on HexDocs

## Requirements

- Gleam 1.19.2 or newer (the version CI uses).
- Erlang/OTP 28 in CI.
- Dependencies: `gleam_stdlib`, `gleam_json` and `gleam_time`.

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

Dream JSON works on its own. You don't need the rest of Dream to use it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT — see [LICENSE.md](https://github.com/TrustBound/dream_json/blob/main/LICENSE.md)
