///|
test "wtf16/roundtrip/well-formed" {
  let string = "你好，世界"
  let wtf16 = @wtf16.of_string(string)
  @json.inspect(wtf16.to_string(), content="你好，世界")
  @json.inspect(wtf16.codeunits(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C,
  ])
  @json.inspect(wtf16.to_codeunits(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C,
  ])
  @json.inspect(wtf16.to_codepoints(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C,
  ])
  @json.inspect(wtf16.iter_codepoints().collect(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C,
  ])
}

///|
test "wtf16/roundtrip/well-formed/supplementary" {
  let string = "𠜎𠜏𠜐"
  let wtf16 = @wtf16.of_string(string)
  @json.inspect(wtf16.to_string(), content="𠜎𠜏𠜐")
  @json.inspect(wtf16.codeunits(), content=[
    0xD841, 0xDF0E, 0xD841, 0xDF0F, 0xD841, 0xDF10,
  ])
  @json.inspect(wtf16.to_codeunits(), content=[
    0xD841, 0xDF0E, 0xD841, 0xDF0F, 0xD841, 0xDF10,
  ])
  @json.inspect(wtf16.to_codepoints(), content=[0x2070E, 0x2070F, 0x20710])
  @json.inspect(wtf16.iter_codepoints().collect(), content=[
    0x2070E, 0x2070F, 0x20710,
  ])
}

///|
test "wtf16/roundtrip/malformed/unpaired" {
  let codeunits : FixedArray[UInt16] = [0xD800, 0x0041]
  let wtf16 = @wtf16.of_codeunits(codeunits)
  @json.inspect(wtf16.to_codeunits(), content=[0xD800, 0x0041])
  @json.inspect(wtf16.to_codepoints(), content=[0xD800, 0x0041])
  @json.inspect(wtf16.iter_codepoints().collect(), content=[0xD800, 0x0041])
  @json.inspect(try? wtf16.to_string(), content={ "Err": ["Malformed", 1] })
}

///|
test "wtf16/roundtrip/malformed/low-surrogate-first" {
  let codeunits : FixedArray[UInt16] = [0xDC00, 0x0041]
  let wtf16 = @wtf16.of_codeunits(codeunits)
  @json.inspect(wtf16.to_codeunits(), content=[0xDC00, 0x0041])
  @json.inspect(wtf16.to_codepoints(), content=[0xDC00, 0x0041])
  @json.inspect(wtf16.iter_codepoints().collect(), content=[0xDC00, 0x0041])
  @json.inspect(try? wtf16.to_string(), content={ "Err": ["Malformed", 0] })
}

///|
test "wtf16/roundtrip/malformed/truncated-surrogate" {
  let codeunits : FixedArray[UInt16] = [0xD800]
  let wtf16 = @wtf16.of_codeunits(codeunits)
  @json.inspect(wtf16.to_codeunits(), content=[0xD800])
  @json.inspect(wtf16.to_codepoints(), content=[0xD800])
  @json.inspect(wtf16.iter_codepoints().collect(), content=[0xD800])
  @json.inspect(try? wtf16.to_string(), content={ "Err": ["Malformed", 0] })
}

///|
test "wtf16/of_codepoints" {
  let codepoints : FixedArray[@codepoint.CodePoint] = [
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0x2070E, 0x2070F, 0x20710,
  ]
  let wtf16 = @wtf16.of_codepoints(codepoints)
  @json.inspect(wtf16.to_string(), content="你好，世界𠜎𠜏𠜐")
  @json.inspect(wtf16.to_codeunits(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0xD841, 0xDF0E, 0xD841, 0xDF0F, 0xD841,
    0xDF10,
  ])
  @json.inspect(wtf16.to_codepoints(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0x2070E, 0x2070F, 0x20710,
  ])
}

///|
test "wtf16/iter_codepoints" {
  let codeunits : FixedArray[UInt16] = [
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0xD841, 0xDF0E, 0xD841, 0xDF0F, 0xD841,
    0xDF10, 0xD800, 0x0041, 0xDC00, 0x0042, 0xD800,
  ]
  let wtf16 = @wtf16.of_codeunits(codeunits)
  @json.inspect(wtf16.iter_codepoints().collect(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0x2070E, 0x2070F, 0x20710, 0xD800, 0x0041,
    0xDC00, 0x0042, 0xD800,
  ])
  let mut count = 0
  let array = []
  for codepoint in wtf16.iter_codepoints() {
    if count > 5 {
      break
    } else {
      count += 1
      array.push(codepoint)
    }
  }
  @json.inspect(array, content=[0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C, 0x2070E])
}

///|
test "impl ToJson for Wtf16" {
  let wtf16 = @wtf16.of_string("你好，世界")
  @json.inspect(wtf16.to_json(), content=[
    0x4F60, 0x597D, 0xFF0C, 0x4E16, 0x754C,
  ])
}
