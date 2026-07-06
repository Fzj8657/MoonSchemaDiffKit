///|
fn main {
  let old_fields : Array[@schema.FieldSpec] = []
  let next_fields : Array[@schema.FieldSpec] = []
  for index = 0; index < 5000; index = index + 1 {
    old_fields.push(@schema.FieldSpec::new("field_\{index}", Integer, false))
    next_fields.push(
      @schema.FieldSpec::new(
        "field_\{index}",
        if index % 1000 == 0 {
          Text
        } else {
          Integer
        },
        false,
      ),
    )
  }
  next_fields.push(@schema.FieldSpec::new("new_optional", Text, false))
  let report = @schema.diff(
    @schema.Schema::new("large", 1, old_fields),
    @schema.Schema::new("large", 2, next_fields),
  )
  println("fields_old,fields_new,changes,backward,forward")
  println(
    "5000,5001,\{report.changes.length()},\{report.backward_compatible},\{report.forward_compatible}",
  )
}
