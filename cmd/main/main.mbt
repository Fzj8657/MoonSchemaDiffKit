///|
/// Entry point for the CLI or runnable program in this template.
/// Keep main focused; move logic into the library package.
/// Run with `moon run cmd/main` from the project root.
fn main {
  let old = @schema.Schema::new("customer", 1, [
    @schema.FieldSpec::new("id", Integer, true),
    @schema.FieldSpec::new("mail", Text, true),
  ])
  let next = @schema.Schema::new("customer", 2, [
    @schema.FieldSpec::new("id", Integer, true),
    @schema.FieldSpec::new("email", Text, true),
    @schema.FieldSpec::new("nickname", Text, false),
  ])
  let report = @schema.diff(old, next)
  println(report.to_json())
  for step in report.migration_steps() {
    println(step)
  }
  println(@schema.audit_evolution([old, next]).to_json())
}
