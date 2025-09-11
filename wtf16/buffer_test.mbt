///|
test "buffer/write_char" {
  let buf = @wtf16.buffer()
  buf.write_char('A')
  buf.write_char('中')
  buf.write_char('𠜎')
  @json.inspect(buf.length(), content=4)
  @json.inspect(buf.to_wtf16().to_codeunits(), content=[
    0x0041, 0x4E2D, 0xD841, 0xDF0E,
  ])
  @json.inspect(buf.to_wtf16().to_string(), content="A中𠜎")
}

///|
test "buffer/write_string" {
  let buf = @wtf16.buffer()
  buf.write_string("A中𠜎")
  @json.inspect(buf.length(), content=4)
  @json.inspect(buf.to_wtf16().to_codeunits(), content=[
    0x0041, 0x4E2D, 0xD841, 0xDF0E,
  ])
  @json.inspect(buf.to_wtf16().to_string(), content="A中𠜎")
}

///|
test "buffer/write_codeunit/well-formed" {
  let buf = @wtf16.buffer()
  buf.write_codeunit(0x0041)
  buf.write_codeunit(0x4E2D)
  buf.write_codeunit(0xD841)
  buf.write_codeunit(0xDF0E)
  @json.inspect(buf.length(), content=4)
  @json.inspect(buf.to_wtf16().to_codeunits(), content=[
    0x0041, 0x4E2D, 0xD841, 0xDF0E,
  ])
  @json.inspect(buf.to_wtf16().to_string(), content="A中𠜎")
}

///|
test "buffer/write_codeunit/malformed" {
  let buf = @wtf16.buffer()
  buf.write_codeunit(0xD800)
  buf.write_codeunit(0x0041)
  @json.inspect(buf.length(), content=2)
  @json.inspect(buf.to_wtf16().to_codeunits(), content=[0xD800, 0x0041])
  @json.inspect(try? buf.to_wtf16().to_string(), content={
    "Err": ["Malformed", 1],
  })
}

///|
test "buffer/capacity" {
  let buf = @wtf16.buffer(capacity=2)
  @json.inspect(buf.capacity() >= 2, content=true)
  buf.write_string("A中𠜎")
  @json.inspect(buf.capacity() >= buf.length(), content=true)
}

///|
test "buffer/write_codepoint" {
  let buf = @wtf16.buffer()
  buf.write_codepoint(0x0041)
  buf.write_codepoint(0x4E2D)
  buf.write_codepoint(0x2070E)
  @json.inspect(buf.length(), content=4)
  @json.inspect(buf.to_wtf16().to_codeunits(), content=[
    0x0041, 0x4E2D, 0xD841, 0xDF0E,
  ])
  @json.inspect(buf.to_wtf16().to_string(), content="A中𠜎")
}
