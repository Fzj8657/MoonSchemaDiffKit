///|
fn field(
  name : String,
  kind : @moonschemadiffkit.ValueType,
  required : Bool,
) -> @moonschemadiffkit.FieldSpec {
  @moonschemadiffkit.FieldSpec::new(name, kind, required)
}

///|
test "optional addition is backward compatible" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [
    field("id", Integer, true),
  ])
  let next = @moonschemadiffkit.Schema::new("user", 2, [
    field("id", Integer, true),
    field("nickname", Text, false),
  ])
  let report = @moonschemadiffkit.diff(old, next)
  assert_true(report.backward_compatible)
  assert_true(report.forward_compatible)
}

///|
test "required addition requires backfill" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [])
  let next = @moonschemadiffkit.Schema::new("user", 2, [
    field("id", Integer, true),
  ])
  let report = @moonschemadiffkit.diff(old, next)
  assert_false(report.backward_compatible)
  assert_true(report.migration_steps() == ["backfill required field id"])
}

///|
test "removal breaks old readers" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [
    field("name", Text, false),
  ])
  let next = @moonschemadiffkit.Schema::new("user", 2, [])
  let report = @moonschemadiffkit.diff(old, next)
  assert_true(report.backward_compatible)
  assert_false(report.forward_compatible)
}

///|
test "type change breaks both directions" {
  let old = @moonschemadiffkit.Schema::new("event", 1, [
    field("value", Integer, true),
  ])
  let next = @moonschemadiffkit.Schema::new("event", 2, [
    field("value", Text, true),
  ])
  let report = @moonschemadiffkit.diff(old, next)
  assert_false(report.backward_compatible)
  assert_false(report.forward_compatible)
}

///|
test "optional to required is backward breaking" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [
    field("email", Text, false),
  ])
  let next = @moonschemadiffkit.Schema::new("user", 2, [
    field("email", Text, true),
  ])
  assert_false(@moonschemadiffkit.diff(old, next).backward_compatible)
}

///|
test "required to optional is forward breaking" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [
    field("email", Text, true),
  ])
  let next = @moonschemadiffkit.Schema::new("user", 2, [
    field("email", Text, false),
  ])
  assert_false(@moonschemadiffkit.diff(old, next).forward_compatible)
}

///|
test "same-shape removal and addition produce rename hint" {
  let old = @moonschemadiffkit.Schema::new("user", 1, [
    field("mail", Text, true),
  ])
  let next = @moonschemadiffkit.Schema::new("user", 2, [
    field("email", Text, true),
  ])
  let report = @moonschemadiffkit.diff(old, next)
  assert_eq(report.rename_hints.length(), 1)
  assert_eq(report.rename_hints[0].confidence, 80)
}

///|
test "identical schema is fully compatible" {
  let fields = [field("id", Integer, true), field("active", Boolean, false)]
  let report = @moonschemadiffkit.diff(
    @moonschemadiffkit.Schema::new("user", 1, fields),
    @moonschemadiffkit.Schema::new("user", 2, fields),
  )
  assert_true(report.full_compatible())
  assert_eq(report.changes.length(), 0)
}
