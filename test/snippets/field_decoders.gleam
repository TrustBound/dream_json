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
