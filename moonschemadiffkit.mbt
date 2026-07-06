///|
pub(all) enum ValueType {
  Text
  Integer
  Decimal
  Boolean
} derive(Debug, Eq)

///|
pub(all) struct FieldSpec {
  name : String
  kind : ValueType
  required : Bool
} derive(Debug, Eq)

///|
pub(all) struct Schema {
  name : String
  version : Int
  fields : Array[FieldSpec]
} derive(Debug)

///|
pub(all) enum ChangeKind {
  Added
  Removed
  TypeChanged
  RequiredChanged
} derive(Debug, Eq)

///|
pub(all) struct SchemaChange {
  field : String
  kind : ChangeKind
  breaking_backward : Bool
  breaking_forward : Bool
  reason : String
} derive(Debug)

///|
pub(all) struct RenameHint {
  removed_field : String
  added_field : String
  confidence : Int
} derive(Debug, Eq)

///|
pub(all) struct DiffReport {
  from_version : Int
  to_version : Int
  changes : Array[SchemaChange]
  rename_hints : Array[RenameHint]
  backward_compatible : Bool
  forward_compatible : Bool
} derive(Debug)

///|
pub fn FieldSpec::new(
  name : String,
  kind : ValueType,
  required : Bool,
) -> FieldSpec {
  { name, kind, required }
}

///|
pub fn Schema::new(
  name : String,
  version : Int,
  fields : Array[FieldSpec],
) -> Schema {
  { name, version, fields }
}

///|
fn find_field(fields : Array[FieldSpec], name : String) -> FieldSpec? {
  for field in fields {
    if field.name == name {
      return Some(field)
    }
  }
  None
}

///|
fn same_shape(a : FieldSpec, b : FieldSpec) -> Bool {
  a.kind == b.kind && a.required == b.required
}

///|
fn rename_hints(old : Schema, next : Schema) -> Array[RenameHint] {
  let hints : Array[RenameHint] = []
  for before in old.fields {
    if find_field(next.fields, before.name) is None {
      for after in next.fields {
        if find_field(old.fields, after.name) is None &&
          same_shape(before, after) {
          hints.push({
            removed_field: before.name,
            added_field: after.name,
            confidence: 80,
          })
        }
      }
    }
  }
  hints
}

///|
pub fn diff(old : Schema, next : Schema) -> DiffReport {
  let changes : Array[SchemaChange] = []
  for before in old.fields {
    match find_field(next.fields, before.name) {
      None =>
        changes.push({
          field: before.name,
          kind: Removed,
          breaking_backward: false,
          breaking_forward: true,
          reason: "new writers no longer provide a field expected by old readers",
        })
      Some(after) =>
        if before.kind != after.kind {
          changes.push({
            field: before.name,
            kind: TypeChanged,
            breaking_backward: true,
            breaking_forward: true,
            reason: "field value type changed",
          })
        } else if before.required != after.required {
          let tightened = !before.required && after.required
          changes.push({
            field: before.name,
            kind: RequiredChanged,
            breaking_backward: tightened,
            breaking_forward: !tightened,
            reason: if tightened {
              "optional field became required"
            } else {
              "required field became optional"
            },
          })
        }
    }
  }
  for after in next.fields {
    if find_field(old.fields, after.name) is None {
      changes.push({
        field: after.name,
        kind: Added,
        breaking_backward: after.required,
        breaking_forward: false,
        reason: if after.required {
          "required field is absent from old data"
        } else {
          "optional field addition is backward compatible"
        },
      })
    }
  }
  let mut backward = true
  let mut forward = true
  for change in changes {
    if change.breaking_backward {
      backward = false
    }
    if change.breaking_forward {
      forward = false
    }
  }
  {
    from_version: old.version,
    to_version: next.version,
    changes,
    rename_hints: rename_hints(old, next),
    backward_compatible: backward,
    forward_compatible: forward,
  }
}

///|
pub fn DiffReport::full_compatible(self : DiffReport) -> Bool {
  self.backward_compatible && self.forward_compatible
}

///|
pub fn DiffReport::migration_steps(self : DiffReport) -> Array[String] {
  let steps : Array[String] = []
  for hint in self.rename_hints {
    steps.push("rename \{hint.removed_field} to \{hint.added_field}")
  }
  for change in self.changes {
    match change.kind {
      Added =>
        if change.breaking_backward {
          steps.push("backfill required field \{change.field}")
        }
      Removed => steps.push("stop reading field \{change.field} before removal")
      TypeChanged => steps.push("convert values for field \{change.field}")
      RequiredChanged =>
        if change.breaking_backward {
          steps.push("backfill field \{change.field} before requiring it")
        }
    }
  }
  steps
}

///|
pub fn DiffReport::to_json(self : DiffReport) -> String {
  "{\"from\":\{self.from_version},\"to\":\{self.to_version},\"changes\":\{self.changes.length()},\"rename_hints\":\{self.rename_hints.length()},\"backward_compatible\":\{self.backward_compatible},\"forward_compatible\":\{self.forward_compatible}}"
}
