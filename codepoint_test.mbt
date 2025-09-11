///|
test "codepoint" {
  let codepoint = @wtf.codepoint(0x1F600)
  @json.inspect(codepoint.to_json(), content=0x1F600)
}

///|
test "codepoint/invalid" {
  @json.inspect(try? @wtf.codepoint(-1), content={ "Err": "NotACodePoint" })
  @json.inspect(try? @wtf.codepoint(0x110000), content={
    "Err": "NotACodePoint",
  })
}
