///|
pub typealias @wtf16.Wtf16

///|
pub typealias @wtf8.Wtf8

///|
pub typealias @wtf16.Buffer as Wtf16Buffer

///|
pub typealias @wtf8.Buffer as Wtf8Buffer

///|
pub fn wtf16_to_wtf8(wtf16 : @wtf16.Wtf16) -> @wtf8.Wtf8 {
  let wtf16 = wtf16.codeunits()
  let buf = @wtf8.buffer()
  let len = wtf16.length()
  for pos = 0; pos < len; {
    let p = wtf16[pos]
    if p < 0x007F {
      buf.write_byte(p.to_byte())
      continue pos + 1
    }
    if p < 0x07FF {
      let p = p.to_int()
      buf.write_byte((0xC0 | ((p >> 6) & 0x1F)).to_byte())
      buf.write_byte((0x80 | (p & 0x3F)).to_byte())
      continue pos + 1
    }
    if p >= 0xD800 &&
      p <= 0xDBFF &&
      pos + 1 < len &&
      wtf16[pos + 1] is (0xDC00..=0xDFFF) {
      let p2 = wtf16[pos + 1]
      let v = ((p.to_int() - 0xD800) << 10) + (p2.to_int() - 0xDC00) + 0x10000
      buf.write_byte((0xF0 | ((v >> 18) & 0x07)).to_byte())
      buf.write_byte((0x80 | ((v >> 12) & 0x3F)).to_byte())
      buf.write_byte((0x80 | ((v >> 6) & 0x3F)).to_byte())
      buf.write_byte((0x80 | (v & 0x3F)).to_byte())
      continue pos + 2
    }
    let p = p.to_int()
    buf.write_byte((0xE0 | ((p >> 12) & 0x0F)).to_byte())
    buf.write_byte((0x80 | ((p >> 6) & 0x3F)).to_byte())
    buf.write_byte((0x80 | (p & 0x3F)).to_byte())
    continue pos + 1
  }
  buf.to_wtf8()
}

///|
pub fn wtf8_to_wtf16(wtf8 : @wtf8.Wtf8) -> @wtf16.Wtf16 {
  let wtf8 = wtf8.codeunits()
  let buf = @wtf16.buffer()
  loop wtf8[:] {
    [] => break
    [0x00..=0x7F as b0, .. rest] => {
      buf.write_uint16(b0.to_uint16())
      continue rest
    }
    [0xC2..=0xDF as b0, b1, .. rest] => {
      let b0 = b0.to_int()
      let b1 = b1.to_int()
      buf.write_uint16((((b0 & 0x1F) << 6) | (b1 & 0x3F)).to_uint16())
      continue rest
    }
    [0xE0..=0xEF as b0, b1, b2, .. rest] => {
      let b0 = b0.to_int()
      let b1 = b1.to_int()
      let b2 = b2.to_int()
      let c = ((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F)
      buf.write_uint16(c.to_uint16())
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
      let v = c - 0x10000
      let high = 0xD800 + ((v >> 10) & 0x3FF)
      let low = 0xDC00 + (v & 0x3FF)
      buf.write_uint16(high.to_uint16())
      buf.write_uint16(low.to_uint16())
      continue rest
    }
    [..] => abort("Malformed WTF-8 sequence")
  }
  buf.to_wtf16()
}
