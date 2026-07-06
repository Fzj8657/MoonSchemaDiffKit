///|
pub(all) struct SchemaIssue {
  field : String
  message : String
} derive(Debug, Eq)

///|
pub(all) struct EvolutionTransition {
  from_version : Int
  to_version : Int
  report : DiffReport
} derive(Debug)

///|
pub(all) struct EvolutionAudit {
  valid : Bool
  issues : Array[SchemaIssue]
  transitions : Array[EvolutionTransition]
  backward_safe : Bool
  forward_safe : Bool
  breaking_transitions : Int
  migration_steps : Array[String]
} derive(Debug)

///|
pub fn Schema::validate(self : Schema) -> Array[SchemaIssue] {
  let issues : Array[SchemaIssue] = []
  if self.name == "" {
    issues.push({ field: "", message: "schema name must not be empty" })
  }
  if self.version < 0 {
    issues.push({ field: "", message: "schema version must not be negative" })
  }
  for index = 0; index < self.fields.length(); index = index + 1 {
    let field = self.fields[index]
    if field.name == "" {
      issues.push({ field: "", message: "field name must not be empty" })
    }
    for previous = 0; previous < index; previous = previous + 1 {
      if self.fields[previous].name == field.name {
        issues.push({ field: field.name, message: "duplicate field name" })
        break
      }
    }
  }
  issues
}

///|
fn push_unique(values : Array[String], value : String) -> Unit {
  if !values.contains(value) {
    values.push(value)
  }
}

///|
/// Audits a sequence of schema versions in the supplied order.
pub fn audit_evolution(schemas : Array[Schema]) -> EvolutionAudit {
  let issues : Array[SchemaIssue] = []
  for schema in schemas {
    for issue in schema.validate() {
      issues.push(issue)
    }
  }
  for index = 1; index < schemas.length(); index = index + 1 {
    if schemas[index].name != schemas[index - 1].name {
      issues.push({
        field: "",
        message: "all versions in an evolution chain must share a schema name",
      })
    }
    if schemas[index].version <= schemas[index - 1].version {
      issues.push({
        field: "",
        message: "schema versions must be strictly increasing",
      })
    }
  }
  if issues.length() > 0 {
    return {
      valid: false,
      issues,
      transitions: [],
      backward_safe: false,
      forward_safe: false,
      breaking_transitions: 0,
      migration_steps: [],
    }
  }
  let transitions : Array[EvolutionTransition] = []
  let steps : Array[String] = []
  let mut backward = true
  let mut forward = true
  let mut breaking = 0
  for index = 1; index < schemas.length(); index = index + 1 {
    let report = diff(schemas[index - 1], schemas[index])
    if !report.backward_compatible || !report.forward_compatible {
      breaking = breaking + 1
    }
    backward = backward && report.backward_compatible
    forward = forward && report.forward_compatible
    for step in report.migration_steps() {
      push_unique(
        steps,
        "v\{schemas[index - 1].version}->v\{schemas[index].version}: \{step}",
      )
    }
    transitions.push({
      from_version: schemas[index - 1].version,
      to_version: schemas[index].version,
      report,
    })
  }
  {
    valid: true,
    issues,
    transitions,
    backward_safe: backward,
    forward_safe: forward,
    breaking_transitions: breaking,
    migration_steps: steps,
  }
}

///|
pub fn EvolutionAudit::to_json(self : EvolutionAudit) -> String {
  "{\"valid\":\{self.valid},\"transitions\":\{self.transitions.length()},\"breaking_transitions\":\{self.breaking_transitions},\"backward_safe\":\{self.backward_safe},\"forward_safe\":\{self.forward_safe},\"issues\":\{self.issues.length()}}"
}
