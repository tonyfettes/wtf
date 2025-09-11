///|
pub suberror NotACodePoint derive(ToJson(style="flat"), Show)

///|
pub fn codepoint(value : Int) -> @codepoint.CodePoint raise NotACodePoint {
  if value < 0 || value > 0x10FFFF {
    raise NotACodePoint
  }
  CodePoint(value)
}
