///|
pub(all) suberror NotACodePoint derive(Show, ToJson(style="flat"))

///|
pub(all) struct CodePoint(Int)

///|
pub impl ToJson for CodePoint with to_json(self : CodePoint) -> Json {
  self.0.to_json()
}
