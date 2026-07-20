# SCOPE.md — terraform-fabric-warehouse

Standalone module owning a single keystone resource, `fabric_warehouse.this`, inside an existing Fabric
workspace. It creates and manages one Warehouse item — display name, optional folder placement, an
optional creation-time `configuration.collation_type`, and an optional `tags` reference set — and owns
no child/relationship records of its own. Workspace, folder, and tag lifecycle are entirely out of scope;
this module only consumes their IDs.

`fabric_warehouse` is **confirmed to have no `definition` argument** (live schema, microsoft/fabric
v1.12.0) — it is a plain property-shaped resource, unlike its `terraform-fabric-lakehouse` sibling in this
batch. This module has no `definition`-related variables and should not be treated as a
`definition`-carrying pattern reference; consult `terraform-fabric-lakehouse`'s SCOPE.md/README for that
pattern instead.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `workspace_id` | `string` | `terraform-fabric-workspace` (`id` output) |
| `folder_id` | `string` (optional) | `terraform-fabric-folder` (`id` output) |
| `tags` | `set(string)` (optional) | `terraform-fabric-tag` (`id` output, once authored) |

## 🔑 Required Fabric / Entra Permissions

- **Fabric workspace role: Contributor or higher** (Contributor, Member, or Admin) on the target
  workspace — required to create, modify, or delete a Warehouse (source:
  [Roles in workspaces in Microsoft Fabric](https://learn.microsoft.com/fabric/fundamentals/roles-workspaces)).
  Viewer cannot create or modify a Warehouse.
- **Entra / Microsoft Graph API permissions: none beyond the client-credentials flow itself.** Fabric
  service principal authentication does not use delegated Entra API permission scopes. Access is governed
  by the Fabric tenant setting and workspace role below, not an Entra app-role grant.
- If `tags` is populated, the calling principal additionally needs whatever Fabric permission governs
  associating existing `fabric_tag` resources — not independently verified here; confirm against
  `terraform-fabric-tag`'s own SCOPE.md once authored.

## Microsoft Fabric Prerequisites

- The target workspace's capacity must be `Active` (not paused) — capacity-hosted item reads/writes,
  including Warehouse creation, can fail or leave Terraform state out of sync otherwise.
- The tenant-level **"Service principals can use Fabric APIs"** setting (Fabric Admin Portal → Tenant
  settings → Developer settings) must already be enabled by a Fabric tenant administrator before any
  Service Principal or Managed Identity can call the Fabric API at all (source:
  [Identity support](https://learn.microsoft.com/rest/api/fabric/articles/identity-support),
  [Service principals in Fabric Data Warehouse](https://learn.microsoft.com/fabric/data-warehouse/service-principals)).
  Enabled by default for new customers, but never assume without confirmation in a regulated tenant.
- The calling principal must be explicitly added to the target workspace with Contributor role or
  higher — tenant-wide API access alone does not grant workspace-level permissions.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Warehouse GUID | Any module referencing this Warehouse as a target |
| `display_name` | Warehouse display name, as applied | Informational |
| `collation_type` | Warehouse's collation type, as reported by the provider | Informational |
| `created_date` | Date/time the Warehouse was created | Informational / auditing |
| `last_updated_time` | Date/time the Warehouse was last updated | Informational / auditing |
| `connection_string` | SQL connection string | **sensitive** — data-plane tooling outside Terraform, out-of-band only |

## Provider gotchas

- **No `definition` argument on this resource.** Confirmed directly against the live v1.12.0 schema
  (provider documentation, provider_doc_id 12766501): `fabric_warehouse` has no `definition`, `format`,
  or `definition_update_enabled` argument. Do not model a `definition` variable for this module, and do
  not expect callers to be able to bootstrap Warehouse content the way `terraform-fabric-lakehouse` does.
- **`configuration` is FORCE-NEW.** Any change — including setting it for the first time on an
  already-applied Warehouse or changing `collation_type` — recreates the Warehouse. There is no in-place
  mutation path in the provider.
- **`configuration` and `timeouts` are Plugin Framework Attributes, not classic SDKv2 Blocks**, on this
  resource (confirmed live schema, v1.12.0). `main.tf` assigns both directly with `=` — it never uses
  `dynamic "configuration"` or `dynamic "timeouts"`. This mirrors `terraform-fabric-lakehouse`'s
  already-established resolution of the same Attributes-vs-Block question.
- **`tags` is real, live schema** — `Set of String`, "The set of tag IDs" — a closed reference-set of
  `fabric_tag` GUIDs, not azurerm-style free-form key/value tags. This module names its variable `tags`
  directly, matching the provider's own argument name, per this suite's naming conventions (the
  current, corrected convention) — identical situation to `terraform-fabric-lakehouse`. This suite's earlier
  documented naming guidance ("The `fabric` provider has no `tags` argument anywhere in its schema")
  predates this confirmation and is stale for this and 33+ other workspace-hosted item resources.
  **Recommend a human maintainer update this suite's naming-conventions documentation** accordingly; this
  module does not modify that documentation itself.
- **A top-level variable's optionality comes from `default`, not from wrapping the type in `optional()`.**
  `optional()` is valid only as a modifier inside a nested `object({...})` type constraint — using it as
  the entire top-level `type =` of a `variable` block fails `terraform validate` (confirmed directly
  against the Terraform 1.15 parser during authoring; consistent with `terraform-fabric-lakehouse`'s own
  resolution of the same issue).

## Design decisions

- `tags` is named to match the provider's own argument directly (see Provider gotchas above) — it remains
  a closed reference-set of `fabric_tag` GUIDs, not azurerm-style free-form key/value tags, despite the
  shared name — consistent with `terraform-fabric-lakehouse` across the batch.
- No lifecycle guard is placed on `configuration`'s FORCE-NEW behavior — Terraform's own plan output is
  the only signal a caller gets; this is treated as an operational runbook concern (see README §
  Troubleshooting) rather than something the module can enforce.
- This module intentionally has no `definition`, `format`, or `definition_update_enabled` variables —
  adding dead-weight fields that map to nothing in the live schema would either fail `validate` outright
  or silently do nothing, per this suite's "Common mistakes to avoid" convention.
