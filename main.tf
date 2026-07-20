resource "dynatrace_direct_shares" "this" {
 document_id = var.document_id
 access = var.access

 dynamic "recipients" {
 for_each = length(var.recipients) > 0 ? [var.recipients]: []

 content {
 dynamic "recipient" {
 for_each = recipients.value

 content {
 id = recipient.value.id
 type = try(recipient.value.type, null)
 }
 }
 }
 }
}
