///|
struct Wtf16(FixedArray[UInt16]) derive(Eq)

///|
pub suberror Malformed Int derive(Show)

///|
fn is_valid_utf16(array : FixedArray[UInt16]) -> Int {
  let len = array.length()
  for pos = 0; pos < len; {
    let b = array.unsafe_get(pos)
    match b {
      _..<0xD800 | 0xE000..<_ => continue pos + 1
      0xDC00..=0xDFFF => return -pos - 1
      0xD800..=0xDBFF => {
        if pos + 1 >= len {
          return -pos - 1
        }
        let b2 = array.unsafe_get(pos + 1)
        if !(b2 is (0xDC00..=0xDFFF)) {
          return -pos - 2
        }
        continue pos + 2
      }
    }
  } else {
    0
  }
}

///|
fn FixedArray::unsafe_reinterpret_as_string(
  self : FixedArray[UInt16],
) -> String = "%identity"

///|
pub fn Wtf16::to_string(self : Wtf16) -> String raise Malformed {
  let err = is_valid_utf16(self.0)
  if err < 0 {
    raise Malformed(-err - 1)
  }
  self.0.unsafe_reinterpret_as_string()
}

///|
pub fn Wtf16::codeunits(self : Wtf16) -> @array.ConstArray[UInt16] {
  @array.ConstArray::from_fixedarray(self.0)
}

///|
pub fn Wtf16::to_codepoints(self : Wtf16) -> FixedArray[Int] {
  let len = self.0.length()
  let buf = []
  for pos = 0; pos < len; {
    let p = self.0.unsafe_get(pos)
    if p < 0xD800 || p > 0xDFFF {
      buf.push(p.to_int())
      continue pos + 1
    }
    if p >= 0xD800 &&
      p <= 0xDBFF &&
      pos + 1 < len &&
      self.0.unsafe_get(pos + 1) is (0xDC00..=0xDFFF) {
      let p2 = self.0.unsafe_get(pos + 1)
      let v = ((p.to_int() - 0xD800) << 10) + (p2.to_int() - 0xDC00) + 0x10000
      buf.push(v)
      continue pos + 2
    }
    buf.push(p.to_int())
    continue pos + 1
  }
  FixedArray::from_array(buf)
}

///|
struct Buffer {
  mut buf : FixedArray[UInt16]
  mut len : Int
}

///|
pub fn buffer(capacity? : Int = 0) -> Buffer {
  let cap = if capacity < 0 { 0 } else { capacity }
  Buffer::{ buf: FixedArray::make(cap, 0), len: 0 }
}

///|
pub fn Buffer::length(self : Buffer) -> Int {
  self.len
}

///|
pub fn Buffer::capacity(self : Buffer) -> Int {
  self.buf.length()
}

///|
fn Buffer::grow(self : Buffer, by~ : Int) -> Unit {
  let new_len = self.len + by
  let mut cap = self.buf.length()
  if new_len <= cap {
    return
  }
  if cap == 0 {
    cap = 8
  }
  while new_len > cap {
    cap *= 2
  }
  let new_buf : FixedArray[UInt16] = FixedArray::make(cap, 0)
  new_buf.unsafe_blit(0, self.buf, 0, self.len)
  self.buf = new_buf
}

///|
pub fn Buffer::write_uint16(self : Buffer, value : UInt16) -> Unit {
  self.grow(by=1)
  self.buf.unsafe_set(self.len, value)
  self.len += 1
}

///|
pub fn Buffer::write_char(self : Buffer, value : Char) -> Unit {
  match value {
    '\u{0000}'..='\u{FFFF}' => {
      self.grow(by=1)
      self.buf.unsafe_set(self.len, value.to_int().to_uint16())
      self.len += 1
    }
    '\u{10000}'..='\u{10FFFF}' => {
      let v = value.to_int() - 0x10000
      let high = 0xD800 + ((v >> 10) & 0x3FF)
      let low = 0xDC00 + (v & 0x3FF)
      self.grow(by=2)
      self.buf.unsafe_set(self.len, high.to_uint16())
      self.buf.unsafe_set(self.len + 1, low.to_uint16())
      self.len += 2
    }
  }
}

///|
pub fn Buffer::write_string(self : Buffer, value : String) -> Unit {
  let len = value.length()
  self.grow(by=len)
  for i in 0..<len {
    let c = value.unsafe_charcode_at(i)
    self.buf.unsafe_set(self.len + i, c.to_uint16())
  }
  self.len += len
}

///|
pub fn Buffer::to_wtf16(self : Buffer) -> Wtf16 {
  let buf = self.buf
  let len = self.len
  if len < buf.length() {
    let new_buf : FixedArray[UInt16] = FixedArray::make(len, 0)
    new_buf.unsafe_blit(0, buf, 0, len)
    Wtf16(new_buf)
  } else {
    Wtf16(buf)
  }
}
