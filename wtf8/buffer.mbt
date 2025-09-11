
///|
struct Buffer {
  mut buf : FixedArray[Byte]
  mut len : Int
}

///|
pub fn Buffer::new(capacity? : Int = 0) -> Buffer {
  let cap = if capacity < 0 { 0 } else { capacity }
  Buffer::{ buf: FixedArray::make(cap, 0x00), len: 0 }
}

pub fn buffer(capacity? : Int = 0) -> Buffer {
  Buffer::new(capacity~)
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

///|
pub fn Buffer::write_codepoint(self : Buffer, codepoint : @codepoint.CodePoint) -> Unit {
  let cp = codepoint.0
  if cp <= 0x7F {
    self.write_byte(cp.to_byte())
  } else if cp <= 0x7FF {
    self.write_byte((0xC0 | ((cp >> 6) & 0x1F)).to_byte())
    self.write_byte((0x80 | (cp & 0x3F)).to_byte())
  } else if cp <= 0xFFFF {
    self.write_byte((0xE0 | ((cp >> 12) & 0x0F)).to_byte())
    self.write_byte((0x80 | ((cp >> 6) & 0x3F)).to_byte())
    self.write_byte((0x80 | (cp & 0x3F)).to_byte())
  } else {
    self.write_byte((0xF0 | ((cp >> 18) & 0x07)).to_byte())
    self.write_byte((0x80 | ((cp >> 12) & 0x3F)).to_byte())
    self.write_byte((0x80 | ((cp >> 6) & 0x3F)).to_byte())
    self.write_byte((0x80 | (cp & 0x3F)).to_byte())
  }
}
