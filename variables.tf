variable "document_id" {
 type = string
 description = <<-EOT
 Required. The ID of the Dynatrace document (workbook/notebook) being shared.

 Pass the `id` output of a `terraform-dynatrace-document` instance — this is an implicit
 cross-module reference; never hardcode a document ID.
 EOT
}

variable "access" {
 type = string
 default = "read"
 description = <<-EOT
 Optional. Access level granted to the recipients of this direct share.

 Confirmed against the live provider schema (`dynatrace_direct_shares`, provider
 `dynatrace-oss/dynatrace` v1.100.0): the field is optional with no provider-documented
 default. Legal values: `read`, `read-write`.

 house default is `read` (the narrowest access level) rather than leaving this
 undocumented-optional, per this module suite's secure-by-default posture — a newly-applied direct
 share should not silently grant write access. Set explicitly to `read-write` to opt into
 broader access.
 EOT

 validation {
 condition = contains(["read", "read-write"], var.access)
 error_message = "var.access must be one of: \"read\", \"read-write\"."
 }
}

variable "recipients" {
 type = map(object({
 id = string
 type = optional(string)
 }))
 default = {}
 description = <<-EOT
 Optional. Caller-keyed map of recipients (users or groups) for this direct share.
 Defaults to an empty map — an empty call produces a direct-share grant with no recipients
 configured, which is the safe/inert default; the caller must add entries to actually share
 the document with anyone.

 Rendered onto the resource's single-instance `recipients` wrapper block (max 1 in the live
 schema) containing a repeatable `recipient` block (max 1000 in the live schema). Each map
 entry:
 id = string # Required. Identifier of the recipient (user or group ID).
 type = optional(string) # Optional. Type of the recipient.
 # Legal values, EXACT casing per the live schema's own
 # description text: "group", "user" (lowercase — this
 # provider's enum convention is otherwise uppercase elsewhere,
 # so do not "correct" this casing without re-verifying against
 # the live schema).

 Example:
 recipients = {
 finance_group = { id = "abc123", type = "group" }
 jane_doe = { id = "def456", type = "user" }
 }
 EOT

 validation {
 condition = alltrue([
 for k, v in var.recipients:
 v.type == null || contains(["group", "user"], v.type)
 ])
 error_message = "Each recipients[*].type, when set, must be one of: \"group\", \"user\" (lowercase, per the live schema)."
 }
}
