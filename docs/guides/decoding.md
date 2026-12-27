# Decode fields and partial updates

## Table of Contents

- [Choose a field decoder](#choose-a-field-decoder)
- [Decode timestamps](#decode-timestamps)

## Choose a field decoder

A profile update can leave a note alone, clear it or replace it. Preserve
all three states until the application authorizes the change. These examples
use a string decoder that rejects null.

| Decoder | Missing key | JSON null | String | Other type |
| --- | --- | --- | --- | --- |
| Gleam `field` | Error | Error | Value | Error |
| `optional_field_decoder` | `None` | Error | `Some(value)` | Error |
| `nullable_field_decoder` | Error | `None` | `Some(value)` | Error |
| `patch_field_decoder` | `Missing` | `Null` | `Value(value)` | Error |

### Decode a profile update <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/field_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_json/json_decoders.{
  type Patch, nullable_field_decoder, optional_field_decoder,
  patch_field_decoder,
}
import gleam/dynamic/decode.{type Decoder, int, string, success}
import gleam/option.{type Option}

pub fn profile_decoder() -> Decoder(
  #(Option(Int), Option(String), Patch(String)),
) {
  use count <- optional_field_decoder("count", int)
  use alias <- nullable_field_decoder("alias", string)
  use note <- patch_field_decoder("note", string)
  success(#(count, alias, note))
}
```

The optional field passes every present value to its inner decoder. An inner
decoder that accepts null can therefore distinguish a present null from
an omitted key. When the two mean the same thing, compose Gleam's
`optional_field` with `optional` and an explicit `None` for absence.
Malformed values still produce a field error.

## Decode timestamps

### Decode a period <a href="https://github.com/TrustBound/dream_json/blob/2.1.0/test/snippets/time_decoders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_json/json_decoders.{optional_timestamp_decoder, timestamp_decoder}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/option.{type Option}
import gleam/time/timestamp.{type Timestamp}

pub fn period_decoder() -> Decoder(#(Timestamp, Option(Timestamp))) {
  use start <- field("start", timestamp_decoder())
  use end <- field("end", optional_timestamp_decoder())
  success(#(start, end))
}
```

Both keys are required. A missing end is an error, while an explicit null
means the period has no known end. The decoder accepts RFC 3339 offsets.
Encoding the same instant writes UTC. A daily schedule or a duration has
different semantics and needs its own schema.
