output "id" {
 value = dynatrace_direct_shares.this.id
 description = "Direct-share grant ID."
}

output "recipient_keys" {
 value = keys(var.recipients)
 description = "The caller-chosen keys of the configured recipients map."
}
