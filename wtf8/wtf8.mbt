///|
struct Wtf8(Bytes) derive(Eq, Show, Hash, Compare, Default)

///|
pub suberror Malformed Int derive(Show, ToJson(style="flat"))

///|
fn validate(bytes : @bytes.View) -> Int {
  loop bytes {
    [] => break -1
    [0x00..=0x7F, .. rest] => continue rest
    [0xC2..=0xDF, 0x80..=0xBf, .. rest] => continue rest
    [0xE0, 0xA0..=0xBF, 0x80..=0xBF, .. rest] => continue rest
    [0xED, 0xA0..=0xBF, 0x80..=0xBF, 0xED, 0xB0..=0xBF, 0x80..=0xBF, ..] as view =>
      return view.start_offset()
    [0xE1..=0xEF, 0x80..=0xBF, 0x80..=0xBF, .. rest] => continue rest
    [0xF0, 0x90..=0xBf, 0x80..=0xBF, 0x80..=0xBF, .. rest] => continue rest
    [0xF1..=0xF3, 0x80..=0xBF, 0x80..=0xBF, 0x80..=0xBF, .. rest] =>
      continue rest
    [0xF4, 0x80..=0x8F, 0x80..=0xBF, 0x80..=0xBF, .. rest] => continue rest
    [..] as view => return view.start_offset()
  }
}

///|
#alias(of_codeunits)
#as_free_fn
pub fn Wtf8::of_bytes(bytes : Bytes) -> Wtf8 raise Malformed {
  let error = validate(bytes)
  if error >= 0 {
    raise Malformed(error)
  }
  bytes
}

///|
#alias(codeunits)
pub fn Wtf8::to_bytes(self : Wtf8) -> Bytes {
  self.0
}

///|
pub fn Wtf8::to_codepoints(self : Wtf8) -> FixedArray[Int] {
  let buf = []
  loop self.0[:] {
    [] => break
    [0x00..=0x7F as b0, .. rest] => {
      buf.push(b0.to_int())
      continue rest
    }
    [0xC2..=0xDF as b0, b1, .. rest] => {
      let b0 = b0.to_int()
      let b1 = b1.to_int()
      let c = ((b0 & 0x1F) << 6) | (b1 & 0x3F)
      buf.push(c)
      continue rest
    }
    [0xE0..=0xEF as b0, b1, b2, .. rest] => {
      let b0 = b0.to_int()
      let b1 = b1.to_int()
      let b2 = b2.to_int()
      let c = ((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F)
      buf.push(c)
      continue rest
    }
    [0xF0..=0xF4 as b0, b1, b2, b3, .. rest] => {
      let b0 = b0.to_int()
      let b1 = b1.to_int()
      let b2 = b2.to_int()
      let b3 = b3.to_int()
      let c = ((b0 & 0x07) << 18) |
        ((b1 & 0x3F) << 12) |
        ((b2 & 0x3F) << 6) |
        (b3 & 0x3F)
      buf.push(c)
      continue rest
    }
    [..] => abort("Malformed WTF-8 sequence")
  }
  FixedArray::from_array(buf)
}

///|
pub impl ToJson for Wtf8 with to_json(self) {
  self.to_bytes().to_array().to_json()
}
