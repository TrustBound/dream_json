# Dream JSON 2.1.0 Release Notes

**Release Date:** Unreleased

## Key Highlights

A partial update can leave a field alone, clear it or set a new value.
Use `patch_field_decoder` to preserve those choices as `Missing`, `Null`
and `Value` until your application decides how to apply the update.

## What's New

- Use `optional_field_decoder` when a key can be absent. If the key exists,
  the inner decoder decides whether to accept its value, including null.
- Use `nullable_field_decoder` when a key must exist but its value can be null.
- Use `timestamp_decoder` for RFC 3339 timestamps with an offset.
  Use `optional_timestamp_decoder` when the value can also be null.

## Testing

On a Mac13,1 running macOS 27.2.1, Gleam 1.19.2 and Erlang/OTP 28,
all 59 tests passed and covered 27 of 27 executable source lines.
The suite checks omitted keys, explicit nulls, invalid values, nested
error paths, offsets and timestamps before the Unix epoch.

## Upgrading

### Migration Guide

Existing encoder calls keep their signatures and output. To use the new
helpers, import `dream_json/json_decoders` alongside `gleam/dynamic/decode`.
The dependency minimums are `gleam_json` 3.0.2 and `gleam_time` 1.6.0.
See the [compatibility table](../COMPATIBILITY.md).

## Documentation

See [field and timestamp decoding](../docs/guides/decoding.md),
[encoding](../docs/guides/getting-started.md) and
[timestamp formatting](../docs/guides/timestamps.md).

## Community

Report an issue with a minimal example in [GitHub Issues](https://github.com/TrustBound/dream_json/issues).
