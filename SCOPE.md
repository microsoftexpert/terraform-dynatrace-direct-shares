# SCOPE.md — terraform-dynatrace-direct-shares

## Design intent
Owns a direct-share grant for a single Dynatrace document (workbook/notebook), specifying an access
level and a caller-keyed collection of recipients (users or groups). Modeled as composite (not
aggregation) since the resource has its own attribute (`access`) beyond the pure relationship, centered
on one document's sharing configuration.

## In scope
- `dynatrace_direct_shares.this` (single instance per document-share grant)
- `recipients` — a single-instance wrapper (`max_items: 1`, confirmed via the live schema) containing a
  repeatable `recipient` set (`max_items: 1000`); modeled as a caller-keyed
  `map(object({ id = string, type = optional(string) }))` rendered via a `dynamic "recipients"` wrapper
  containing a nested `dynamic "recipient"` block.

## Out of scope / consumed by id
- The document being shared is owned by `terraform-dynatrace-document`; referenced here by id only, via
  `document_id`.

## Consumes
| Input | Type | Source module |
|---|---|---|
| `document_id` | `string`, required | `terraform-dynatrace-document` (its `id` output) |

## 🔑 Required OAuth Scopes / API Token Permissions
Confirmed directly against the live provider schema (provider
`dynatrace-oss/dynatrace` v1.100.0). The resource's own documentation states, verbatim:

> Dynatrace SaaS only.
>
> To utilize this resource, please define the environment variables `DT_CLIENT_ID`, `DT_CLIENT_SECRET`,
> `DT_ACCOUNT_ID` with an OAuth client including the following permissions: **Read direct-shares**
> (`document:direct-shares:read`), **Write direct-shares** (`document:direct-shares:write`), and
> **Delete direct-shares** (`document:direct-shares:delete`).

**This resource is OAuth-only — no legacy API-token fallback is documented or accepted.** Unlike most
Settings 2.0 resources in this provider (which typically accept either OAuth or a legacy API token), the
`dynatrace_direct_shares` resource's own schema page names only the OAuth client-credentials mechanism,
consistent with this module suite's auth-model conventions for Platform/Automation-family resources (this
one backs a Grail-native Document, part of the platform Document Service, not a classic environment-scoped
Settings 2.0 object). Platform token is presumed viable as OAuth's long-lived equivalent (same scope
model, mutually exclusive with OAuth client credentials at the provider-config level, per this module
suite's authentication model), but this is not separately confirmed in the resource's own doc page — only
the OAuth-client-credentials path is stated explicitly.

- **OAuth (required — mandatory, not preferred):** grant the OAuth client's IAM policy
  `document:direct-shares:read`, `document:direct-shares:write`, and `document:direct-shares:delete`.
- **API token: not accepted.** Do not provision a legacy API token as this module's sole auth path; it
  will not authenticate this resource.
- **Dynatrace SaaS only** — this resource is not available on Dynatrace Managed, per the resource's own
  documentation note.

## Dynatrace Prerequisites
- The target document must already exist (or be created in the same plan via an implicit reference to
  `terraform-dynatrace-document`'s `id` output).
- The target recipients (users/groups) must already exist — this module does not create them.
- An OAuth client (`DT_CLIENT_ID` / `DT_CLIENT_SECRET` / `DT_ACCOUNT_ID`) provisioned with
  `document:direct-shares:read`, `document:direct-shares:write`, and `document:direct-shares:delete`,
  bound via an IAM policy. A legacy API token alone is not sufficient for this module.
- Target Dynatrace environment is SaaS (this resource is not available on Managed).

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `id` | Direct-share grant ID | Reference only |
| `recipient_keys` | The caller-chosen keys of the configured `recipients` map | Reference only |

## Provider gotchas
- `recipient.type` is optional with legal values `group`/`user` — confirmed lowercase, verbatim from the
  live schema's own description text ("Type of the recipient. Possible values are `group' and `user'"),
  unusual for this provider, whose enums are typically uppercase elsewhere. The module's `variables.tf`
  validation block matches this exact lowercase casing.
- `access` is optional with legal values `read`/`read-write`, also lowercase per the live schema
  ("Access grants. Possible values are `read` and `read-write`"), with **no provider-documented
  default** — the module fills this gap with an explicit Casey's house secure-default of `"read"` (see
  `variables.tf`), not a provider-native default.
- No `ForceNew`/immutability is called out in the resource's documented schema page for `document_id`,
  `access`, or `recipients` — the doc page does not flag any field as immutable. Treat this as
  "not confirmed either way from the doc page" rather than "confirmed mutable"; verify against the raw
  JSON schema (`terraform providers schema -json`) or a live `plan` if immutability behavior matters for
  a specific change.
- This resource is **Dynatrace SaaS only** (not available on Managed), per the resource's own
  documentation note.

## Design decisions
- `recipients` stays modeled as an owned, caller-keyed `map(object({...}))`, matching every other
  nested-repeatable-collection module authored this session, even though the underlying provider block
  uses a `set` for the inner `recipient` — the map key gives stable, non-index-based add/remove
  semantics regardless of the provider's own nesting choice.
