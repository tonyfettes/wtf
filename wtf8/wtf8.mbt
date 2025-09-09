///|
struct Wtf8(Bytes) derive(Eq)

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
struct Buffer {
  mut buf : FixedArray[Byte]
  mut len : Int
}

///|
pub fn buffer(capacity? : Int = 0) -> Buffer {
  let cap = if capacity >= 0 { capacity } else { 0 }
  Buffer::{ buf: FixedArray::make(cap, 0x00), len: 0 }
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
    cap = 16
  }
  while cap < new_len {
    cap *= 2
  }
  let new_buf : FixedArray[Byte] = FixedArray::make(cap, 0x00)
  new_buf.unsafe_blit(0, self.buf, 0, self.len)
  self.buf = new_buf
}

///|
pub fn Buffer::write_byte(self : Buffer, b : Byte) -> Unit {
  self.grow(by=1)
  self.buf[self.len] = b
  self.len += 1
}

///|
pub fn Buffer::write_bytes(self : Buffer, bytes : Bytes) -> Unit {
  let n = bytes.length()
  let len = self.len
  self.grow(by=n)
  self.buf.blit_from_bytes(len, bytes, 0, n)
  self.len = len + n
}

///|
pub fn Buffer::write_bytesview(self : Buffer, bytesview : @bytes.View) -> Unit {
  let n = bytesview.length()
  let len = self.len
  self.grow(by=n)
  self.buf.blit_from_bytes(len, bytesview.data(), bytesview.start_offset(), n)
  self.len = len + n
}

///|
pub fn Buffer::to_wtf8(self : Buffer) -> Wtf8 {
  let buf = self.buf
  let len = self.len
  self.len = 0
  if len < buf.length() {
    let bytes : FixedArray[Byte] = FixedArray::make(len, 0)
    bytes.unsafe_blit(0, buf, 0, len)
    bytes.unsafe_reinterpret_as_bytes()
  } else {
    buf.unsafe_reinterpret_as_bytes()
  }
}
