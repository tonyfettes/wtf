///|
test "Wtf8::of_bytes" {
  let bytes : Bytes = [0xE2, 0x82, 0xAC]
  let wtf8 = @wtf8.of_bytes(bytes)
  @json.inspect(wtf8.to_bytes().to_array(), content=[226, 130, 172])
  @json.inspect(wtf8.to_codepoints(), content=[8364])
}

///|
test "Wtf8::of_bytes/malformed" {
  let bytes : Bytes = [0xE2, 0x28, 0xA1]
  @json.inspect(try? @wtf8.of_bytes(bytes), content={ "Err": ["Malformed", 0] })
}
