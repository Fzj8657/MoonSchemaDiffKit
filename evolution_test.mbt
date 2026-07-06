///|
fn f(
  name : String,
  kind : @moonschemadiffkit.ValueType,
  required : Bool,
) -> @moonschemadiffkit.FieldSpec {
  @moonschemadiffkit.FieldSpec::new(name, kind, required)
}

///|
test "schema validation rejects duplicate fields" {
  let schema = @moonschemadiffkit.Schema::new("user", 1, [
    f("id", Integer, true),
    f("id", Text, false),
  ])
  let issues = schema.validate()
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].field, "id")
}

///|
test "schema validation rejects empty identity" {
  let schema = @moonschemadiffkit.Schema::new("", -1, [f("", Text, false)])
  assert_eq(schema.validate().length(), 3)
}

///|
test "evolution audit requires increasing versions" {
  let audit = @moonschemadiffkit.audit_evolution([
    @moonschemadiffkit.Schema::new("user", 2, []),
    @moonschemadiffkit.Schema::new("user", 1, []),
  ])
  assert_false(audit.valid)
  assert_eq(audit.issues.length(), 1)
}

///|
test "evolution audit rejects mixed schema names" {
  let audit = @moonschemadiffkit.audit_evolution([
    @moonschemadiffkit.Schema::new("user", 1, []),
    @moonschemadiffkit.Schema::new("order", 2, []),
  ])
  assert_false(audit.valid)
}

///|
test "safe evolution chain remains backward compatible" {
  let audit = @moonschemadiffkit.audit_evolution([
    @moonschemadiffkit.Schema::new("user", 1, [f("id", Integer, true)]),
    @moonschemadiffkit.Schema::new("user", 2, [
      f("id", Integer, true),
      f("nick", Text, false),
    ]),
    @moonschemadiffkit.Schema::new("user", 3, [
      f("id", Integer, true),
      f("nick", Text, false),
      f("active", Boolean, false),
    ]),
  ])
  assert_true(audit.valid)
  assert_true(audit.backward_safe)
  assert_eq(audit.transitions.length(), 2)
}

///|
test "audit locates breaking transitions and versions migration steps" {
  let audit = @moonschemadiffkit.audit_evolution([
    @moonschemadiffkit.Schema::new("user", 1, [f("id", Integer, true)]),
    @moonschemadiffkit.Schema::new("user", 2, [f("id", Text, true)]),
    @moonschemadiffkit.Schema::new("user", 3, [
      f("id", Text, true),
      f("tenant", Text, true),
    ]),
  ])
  assert_eq(audit.breaking_transitions, 2)
  assert_true(
    audit.migration_steps.contains("v1->v2: convert values for field id"),
  )
  assert_true(
    audit.migration_steps.contains("v2->v3: backfill required field tenant"),
  )
}

///|
test "empty chain is valid and safe" {
  let audit = @moonschemadiffkit.audit_evolution([])
  assert_true(audit.valid)
  assert_true(audit.backward_safe)
  assert_true(audit.forward_safe)
}
