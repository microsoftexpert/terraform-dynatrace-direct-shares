terraform {
 required_version = ">= 1.12.0"

 required_providers {
 dynatrace = {
 source = "dynatrace-oss/dynatrace"
 version = "~> 1.98"
 }
 }
}

# The caller configures the provider once, outside this module.
#
# dynatrace_direct_shares is OAuth-only (Dynatrace SaaS only) -- no legacy API-token fallback is
# accepted. Provision an OAuth client scoped `document:direct-shares:read`,
# `document:direct-shares:write`, and `document:direct-shares:delete`, bound via an IAM policy, and set:
# DT_CLIENT_ID, DT_CLIENT_SECRET, DT_ACCOUNT_ID
#
# See../../README.md's "Required OAuth Scopes / API Token Permissions" section for the full detail.
provider "dynatrace" {}

module "direct_share" {
 source = "git::https://github.com/microsoftexpert/terraform-dynatrace-direct-shares.git?ref=v1.0.0"

 document_id = "d3f4a5b6-0001-4a2b-8c3d-000000000001" # terraform-dynatrace-document's `id` output

 recipients = {
 finance_readers = {
 id = "7f6e9c2a-1111-4a5b-9c3d-000000000001"
 type = "group"
 }
 }

 # access omitted -- defaults to "read", the house secure default
}

output "direct_share_id" {
 value = module.direct_share.id
}

output "recipient_keys" {
 value = module.direct_share.recipient_keys
}
