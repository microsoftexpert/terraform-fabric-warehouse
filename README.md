# 📊 Microsoft Fabric **Warehouse** Terraform Module

> Manages a single `fabric_warehouse` item inside a Fabric workspace — display name, optional folder
> placement, an optional creation-time `configuration.collation_type`, and a `tags` reference set.
> Targets the `microsoft/fabric` Terraform provider `~> 1.12.0`. Plan-only: this module never applies
> against a live tenant as part of authoring.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12-7B42BC)
![Fabric Provider](https://img.shields.io/badge/fabric-~%3E1.12.0-0F6CBD)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-143551)

---

## 🧩 Overview

- Manages exactly one keystone resource: `fabric_warehouse.this`.
- **`fabric_warehouse` is property-shaped, not payload-shaped.** Unlike its `terraform-fabric-lakehouse` /
 `terraform-fabric-notebook` / `terraform-fabric-data-pipeline` / `terraform-fabric-spark-job-definition` siblings
 in this batch, the live v1.12.0 schema for `fabric_warehouse` has **no `definition` argument, no
 `format` argument, and no `definition_update_enabled` argument at all** — there is nothing to
 bootstrap or template-substitute. This module has no `definition`-related variables whatsoever; do not
 expect the `terraform-fabric-lakehouse` `definition`-map pattern to apply here.
- Defaults to the safest posture at every optional field: workspace-root placement (`folder_id = null`),
 provider-default collation (`configuration = null`), and no tags (`tags = []`).
- Surfaces the Warehouse's collation type, timestamps, and SQL connection string as outputs, marking the
 connection string `sensitive = true`.

> 💡 **Why it matters:** confirming the absence of `definition` up front — rather than assuming every
> data-engineering item module in this suite's "What makes Fabric modules different" point 3 is
> payload-shaped — keeps this module's `variables.tf` from growing dead-weight fields that would either
> fail `validate` outright or, worse, silently do nothing if wired incorrectly. See § Provider / Versions
> for the confirmed schema.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 WS["terraform-fabric-workspace"]:::keystone
 FOLDER["terraform-fabric-folder"]:::sibling
 TAG["terraform-fabric-tag"]:::sibling
 WH["terraform-fabric-warehouse"]:::this

 WS -->|"workspace_id (required)"| WH
 FOLDER -->|"folder_id (optional)"| WH
 TAG -->|"tags (optional)"| WH

 classDef this fill:#0F6CBD,color:#ffffff,stroke:#0F6CBD;
 classDef keystone fill:#143551,color:#ffffff,stroke:#143551;
 classDef sibling fill:#E8EAED,color:#1a1a1a,stroke:#c7ccd1;
```

`terraform-fabric-workspace` is the only required sibling (`workspace_id`); `terraform-fabric-folder` and
`terraform-fabric-tag` are optional siblings feeding `folder_id` and `tags` respectively. This module
never creates a workspace, folder, or tag itself.

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs["Inputs"]
 DN["display_name"]
 DESC["description"]
 WID["workspace_id"]
 FID["folder_id"]
 CFG["configuration.collation_type"]
 TAGS["tags"]
 TO["timeouts"]
 end

 R["fabric_warehouse.this"]:::this

 DN --> R
 DESC --> R
 WID --> R
 FID --> R
 CFG --> R
 TAGS --> R
 TO --> R

 subgraph Outputs["Outputs"]
 ID["id"]
 DNAME["display_name"]
 CT["collation_type"]
 CD["created_date"]
 LU["last_updated_time"]
 CS["connection_string (sensitive)"]
 end

 R --> ID
 R --> DNAME
 R --> CT
 R --> CD
 R --> LU
 R --> CS

 classDef this fill:#0F6CBD,color:#ffffff,stroke:#0F6CBD;
```

**Resource inventory:** 1 resource — `fabric_warehouse.this`.

---

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `microsoft/fabric ~> 1.12.0` |
| Provider configuration | None — no `provider "fabric" {}` block in this module; the caller configures authentication (Service Principal, Managed Identity, or delegated) once at the root, per this suite's Authentication model convention |

**Schema notes that bite:**

- **No `definition` argument — confirmed, not assumed.** The live v1.12.0 schema for `fabric_warehouse`
 has no `definition`, `format`, or `definition_update_enabled` argument. `fabric_warehouse` is a plain
 property-shaped resource; this suite's "What makes Fabric modules different" point 3 groups
 data-engineering items loosely together without spelling out this exception — this module is the
 documented exception for the Warehouse resource specifically.
- **`configuration` is FORCE-NEW.** The provider's own docs state: "Any changes to this configuration
 will result in recreation of the Warehouse." Changing `collation_type` on an already-applied Warehouse
 destroys and recreates it — there is no in-place mutation path. Treat `configuration` as a
 create-time-only decision.
- **`configuration` and `timeouts` are Plugin Framework Attributes, not classic SDKv2 Blocks.** The
 provider's own Example Usage shows `configuration = { collation_type = "..." }` as a flat attribute
 assignment — never `configuration {... }` block syntax. `main.tf` assigns both `configuration` and
 `timeouts` directly with `=` — it does **not** use `dynamic "configuration"` or `dynamic "timeouts"`
 blocks. This mirrors `terraform-fabric-lakehouse`'s already-established resolution of the same
 Attributes-vs-Block question for this provider.
- **`tags` is real, live schema — not azurerm/aws muscle memory.** The provider's `fabric_warehouse`
 resource has a genuine `tags` argument (`Set of String`, "The set of tag IDs") — identical situation to
 `terraform-fabric-lakehouse`. This module names its variable `tags` directly, matching the provider's own
 argument name, per this suite's naming conventions (the current, corrected convention confirmed
 against the live v1.12.0 schema). This suite's older naming-conventions wording ("The `fabric` provider
 has no `tags` argument anywhere in its schema") predates this confirmation and is stale for this and
 33+ other workspace-hosted item resources; a human maintainer should consider updating that section.
 This module does not modify that documentation itself.
- **A top-level variable's optionality comes from `default`, not from wrapping the type in `optional`.**
 `optional(...)` is valid **only** as a modifier on an attribute inside a nested `object({...})` type
 constraint — it is not legal as the entire `type =` expression of a `variable` block (confirmed directly
 against the Terraform 1.15 type-constraint parser during authoring). Every optional variable in this
 module (`description`, `folder_id`, `configuration`, `tags`, `timeouts`) is typed with its bare type
 and made optional purely via `default = <value>`; `optional` is used only for the nested `create` /
 `read` / `update` / `delete` fields inside `timeouts`'s object schema.

---

## 🔑 Required Fabric / Entra Permissions

- **Fabric workspace role: Contributor or higher** (Contributor, Member, or Admin) on the target
 workspace — required to create, modify, or delete a Warehouse
 ([Roles in workspaces in Microsoft Fabric](https://learn.microsoft.com/fabric/fundamentals/roles-workspaces)).
 Viewer cannot create or modify a Warehouse (Viewer can, at most, read via the SQL analytics endpoint if
 additionally granted a SQL access policy — see
 [Service principals in Fabric Data Warehouse](https://learn.microsoft.com/fabric/data-warehouse/service-principals)).
- **Entra / Microsoft Graph API permissions: none beyond the client-credentials flow itself.** Fabric
 service principal authentication does not use delegated Entra API permission scopes — access is
 governed entirely by the Fabric tenant setting and workspace role below, not by an Entra app-role grant.
- If this module is ever composed with `tags` populated, the calling principal additionally needs
 whatever Fabric permission governs reading/associating existing `fabric_tag` resources — verify against
 `terraform-fabric-tag`'s own SCOPE.md once that module exists; not independently re-verified here.

## Microsoft Fabric Prerequisites

- **The target workspace's capacity must be `Active` (not paused).** Capacity-hosted item reads/writes —
 including Warehouse creation — have been observed to fail, time out, or leave Terraform state out of
 sync if the backing capacity is paused (see this suite's Region/Instance/Scope model convention).
- **The tenant-level "Service principals can use Fabric APIs" setting must already be enabled** (Fabric
 Admin Portal → Tenant settings → Developer settings), by a Fabric tenant administrator, before any
 Service Principal or Managed Identity can call the Fabric API at all
 ([Identity support](https://learn.microsoft.com/rest/api/fabric/articles/identity-support);
 [Service principals in Fabric Data Warehouse](https://learn.microsoft.com/fabric/data-warehouse/service-principals)
 confirms the same prerequisite specifically for Warehouse). Enabled by default for new customers per
 Microsoft's tenant-settings documentation, but never assume without confirmation in a regulated tenant.
- The calling Service Principal (or Managed Identity) must be explicitly added to the target workspace
 with **Contributor role or higher** — being enabled tenant-wide for API access does not, by itself,
 grant workspace-level permissions.

---

## 📁 Module Structure

```
terraform-fabric-warehouse/
├── providers.tf # required_version >= 1.12.0; fabric ~> 1.12.0; no provider {} block
├── variables.tf # display_name, description, workspace_id, folder_id, configuration, tags, timeouts
├── main.tf # fabric_warehouse.this — the sole keystone resource
├── outputs.tf # id, display_name, properties.* (connection_string sensitive)
├── README.md # this file
├── SCOPE.md # lightweight standalone scope
└── examples/
 ├── basic/ # default-collation Warehouse, workspace-root placement
 └── complete/ # explicit collation_type, folder_id, tags
```

---

## ⚙️ Quick Start

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-raw-dev"
  workspace_id = module.workspace.id
}
```

The caller configures the `fabric` provider (Service Principal, Managed Identity, or delegated auth) and
`required_providers` once at the root — this module declares no `provider "fabric" {}` block of its own.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `workspace_id` | `string` | `terraform-fabric-workspace` (`id` output) |
| `folder_id` | `string` (optional) | `terraform-fabric-folder` (`id` output) |
| `tags` | `set(string)` (optional) | `terraform-fabric-tag` (`id` output, once authored) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Warehouse GUID | Any module referencing this Warehouse as a target |
| `display_name` | Warehouse display name, as applied | Informational |
| `collation_type` | Warehouse's collation type, as reported by the provider | Informational |
| `created_date` | Date/time the Warehouse was created | Informational / auditing |
| `last_updated_time` | Date/time the Warehouse was last updated | Informational / auditing |
| `connection_string` | SQL connection string (**sensitive**) | Data-plane tooling outside Terraform, out-of-band only |

---

## 📚 Example Library

<details><summary><strong>1 · Default Warehouse, workspace root</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-raw-dev"
  description  = "Raw claims Warehouse (dev). Owner: Data Engineering."
  workspace_id = module.workspace.id
}
```

> 💡 Every secure default applies here: workspace-root placement (`folder_id` omitted), provider-default
> collation (`configuration` omitted), no tags.
</details>

<details><summary><strong>2 · Explicit collation — Latin1_General_100_BIN2_UTF8</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  workspace_id = module.workspace.id

  configuration = {
    collation_type = "Latin1_General_100_BIN2_UTF8"
  }
}
```

> ⚠️ FORCE-NEW: changing `configuration` (including setting it after the fact) recreates the Warehouse.
> Decide this at first apply.
</details>

<details><summary><strong>3 · Explicit collation — Latin1_General_100_CI_AS_KS_WS_SC_UTF8</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  workspace_id = module.workspace.id

  configuration = {
    collation_type = "Latin1_General_100_CI_AS_KS_WS_SC_UTF8"
  }
}
```

> ℹ️ This is the case-insensitive, accent-sensitive collation variant — pick based on downstream T-SQL
> query requirements, not arbitrarily; both values are validated at `terraform validate` via this
> module's `validation {}` block.
</details>

<details><summary><strong>4 · Explicit folder placement</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  workspace_id = module.workspace.id
  folder_id    = module.folder_curated.id
}
```

> 💡 Folder placement is the primary governance surface for this provider (no ARM-style tags); see
> this suite's naming conventions.
</details>

<details><summary><strong>5 · Single tag reference</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  workspace_id = module.workspace.id

  tags = [module.tag_finance.id]
}
```

> 🔒 `tags` is a closed reference-set of pre-existing `fabric_tag` GUIDs, not a free-form key/value tag
> map — see § Provider / Versions "Schema notes that bite."
</details>

<details><summary><strong>6 · Multiple tags + folder placement combined</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  description  = "Curated finance Warehouse. Contains PII — see fabric_tag \"pii\"."
  workspace_id = module.workspace.id
  folder_id    = module.folder_curated.id

  tags = [
    module.tag_pii.id,
    module.tag_finance.id,
  ]
}
```
</details>

<details><summary><strong>7 · Per-operation timeout overrides</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-raw-prod"
  workspace_id = module.workspace.id

  timeouts = {
    create = "30m"
    delete = "10m"
  }
}
```

> ℹ️ `timeouts` is a Plugin Framework Attribute on this resource — assigned directly with `=` in
> `main.tf`, not a `dynamic "timeouts"` block. See § Architecture Notes.
</details>

<details><summary><strong>8 · Ownership/purpose context via `description`</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-loanorigination-curated-prod"
  description  = "Loan origination curated Warehouse. Owner: Lending Data Engineering. Cost center: 4410."
  workspace_id = module.workspace.id
}
```

> 💡 `description` is the free-text governance surface this provider actually has — use it the way a tag
> map's `owner`/`cost-center` keys would be used elsewhere, per this suite's naming conventions.
</details>

<details><summary><strong>9 · Realistic environment-scoped naming (dev/test/prod)</strong></summary>

```hcl
module "warehouse_dev" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-raw-dev"
  workspace_id = module.workspace_dev.id
}

module "warehouse_prod" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-raw-prod"
  workspace_id = module.workspace_prod.id
  folder_id    = module.folder_raw_prod.id

  configuration = {
    collation_type = "Latin1_General_100_BIN2_UTF8"
  }
}
```

> 💡 `display_name` carries environment and purpose since this provider has no ARM-style tag map — see
> this suite's naming conventions.
</details>

<details><summary><strong>10 · Many Warehouses at scale via a caller-side <code>for_each</code></strong></summary>

```hcl
locals {
  warehouses = {
    finance = { display_name = "wh-finance-curated-prod", folder_id = module.folder_finance.id }
    claims  = { display_name = "wh-claims-curated-prod", folder_id = module.folder_claims.id }
    sandbox = { display_name = "wh-sandbox-prod", folder_id = null }
  }
}

module "warehouse" {
  source   = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"
  for_each = local.warehouses

  display_name = each.value.display_name
  workspace_id = module.workspace_prod.id
  folder_id    = each.value.folder_id
}
```

> 💡 This module has no internal `for_each`-keyed children (it is a single-keystone standalone module) —
> scaling to many Warehouses is the **caller's** `for_each` over the module block itself, keyed by a
> stable logical name (never an index), consistent with this suite's `for_each`-over-`count` convention.
</details>

<details><summary><strong>11 · Warehouse alongside a sibling Lakehouse in the same workspace</strong></summary>

```hcl
module "lakehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-lakehouse.git?ref=v1.0.0"

  display_name = "lh-claims-raw-prod"
  workspace_id = module.workspace.id
  folder_id    = module.folder_raw.id
}

module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-claims-curated-prod"
  workspace_id = module.workspace.id
  folder_id    = module.folder_curated.id
}
```

> ℹ️ These two item modules are entirely independent siblings — neither references the other's output;
> both only require `workspace_id` (and optionally `folder_id`).
</details>

<details><summary><strong>12 · Minimal Warehouse with no description (naming-only governance)</strong></summary>

```hcl
module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-sandbox-dev"
  workspace_id = module.workspace_dev.id
}
```

> ℹ️ A minimal, fully-secure-by-default call — every optional field left at its safe default.
</details>

<details><summary><strong>13 · 🏗️ End-to-end composition</strong></summary>

```hcl
module "workspace" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-workspace.git?ref=v1.0.0"

  display_name = "ws-finance-medallion-prod"
  capacity_id  = azurerm_fabric_capacity.this.id
}

module "folder_curated" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-folder.git?ref=v1.0.0"

  display_name = "curated"
  workspace_id = module.workspace.id
}

module "tag_finance" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-tag.git?ref=v1.0.0"

  display_name = "finance"
}

module "warehouse" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-warehouse.git?ref=v1.0.0"

  display_name = "wh-finance-curated-prod"
  description  = "Curated finance Warehouse. Owner: Finance Data Engineering."
  workspace_id = module.workspace.id
  folder_id    = module.folder_curated.id

  configuration = {
    collation_type = "Latin1_General_100_BIN2_UTF8"
  }

  tags = [module.tag_finance.id]
}
```

> 🏗️ Wires `terraform-fabric-workspace`, `terraform-fabric-folder`, and `terraform-fabric-tag` outputs into this
> module's `workspace_id`, `folder_id`, and `tags` inputs — the realistic composition shape for a
> governed workspace.
</details>

---

## 📥 Inputs

**Grouped summary:**

| Group | Variables |
|---|---|
| Identity | `display_name` (required), `description`, `workspace_id` (required) |
| Placement | `folder_id` |
| Creation-time configuration (FORCE-NEW) | `configuration` |
| Governance | `tags` |
| Operational | `timeouts` |

<details><summary><strong>Full object schemas</strong></summary>

```hcl
variable "display_name" {
  type = string
}

variable "description" {
  type    = string
  default = null
}

variable "workspace_id" {
  type = string
}

variable "folder_id" {
  type    = string
  default = null
}

variable "configuration" {
  type = object({
    collation_type = string # "Latin1_General_100_BIN2_UTF8" | "Latin1_General_100_CI_AS_KS_WS_SC_UTF8"
  })
  default = null # FORCE-NEW if ever changed after creation
}

variable "tags" {
  type    = set(string)
  default = []
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive / Conditional |
|---|---|---|
| `id` | Warehouse GUID (primary output) | |
| `display_name` | Warehouse display name, as applied | |
| `collation_type` | Warehouse's collation type, as reported by the provider | |
| `created_date` | Date/time the Warehouse was created | |
| `last_updated_time` | Date/time the Warehouse was last updated | |
| `connection_string` | SQL connection string | **`sensitive = true`** |

---

## 🧠 Architecture Notes

- **Resolved Attributes-vs-Block rendering (mirrors terraform-fabric-lakehouse):** the live v1.12.0 schema
 documents both `configuration` and `timeouts` as `(Attributes)` — Terraform Plugin Framework
 nested-attribute types — never as classic SDKv2 Blocks. `main.tf` assigns both directly with `=`:

 ```hcl
 configuration = var.configuration != null ? {
 collation_type = var.configuration.collation_type
 }: null

 timeouts = var.timeouts != null ? {
 create = var.timeouts.create
 read = var.timeouts.read
 update = var.timeouts.update
 delete = var.timeouts.delete
 }: null
 ```

 There is no `dynamic "configuration"` or `dynamic "timeouts"` block anywhere in this module.
- **No `definition` rendering to speak of.** Unlike `terraform-fabric-lakehouse`, there is no path-keyed
 Attributes Map on this resource — `main.tf` is correspondingly shorter, with only `configuration`,
 `tags`, and `timeouts` as its non-trivial assignments.
- **`configuration` is create-time-only.** Any change recreates the Warehouse (see § Provider / Versions).
 There is no lifecycle guard in `main.tf` preventing this — Terraform's own plan output ("must be
 replaced") is the only warning a caller gets; treat this as an operational runbook concern.
- **A top-level variable's optionality comes from `default`, not `optional`.** Every optional variable
 in this module is typed with its bare type and made optional via `default = <value>` alone; `optional`
 is reserved for the nested `create`/`read`/`update`/`delete` fields inside `timeouts`'s object schema.

---

## 🧱 Design Principles

| Concern | Safe default | Opt-out (caller must be explicit) |
|---|---|---|
| Folder placement | Workspace root (`folder_id = null`) | Supply `folder_id` |
| Collation configuration | Provider default (`configuration = null`) | `configuration = { collation_type = "..." }` — FORCE-NEW |
| Tag association | Empty (`tags = []`) | Supply one or more `fabric_tag` GUIDs |

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newfabricmodules\terraform-fabric-warehouse
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin consumption at `?ref=v1.0.0` — never a branch. This module is plan-only: a human applies from a
reviewed, approved CI pipeline, never from this authoring process.

---

## 🧪 Testing

**Caught by `validate`/`fmt` alone (no live tenant needed):**
- Type errors on any input (wrong type for `display_name`, `workspace_id`, etc.).
- An invalid `configuration.collation_type` value (only the two documented enum values are accepted).

**Only exercised by a live `terraform plan`/`apply` against a real tenant:**
- Whether the calling principal actually holds Contributor-or-higher on the target workspace.
- Whether the target capacity is `Active` (a paused capacity can cause silent state drift, not a
 `validate`-time error).
- Whether the tenant-level "Service principals can use Fabric APIs" setting is actually enabled.

---

## 💬 Example Output

```
$ terraform output

id = "9c858901-8a57-4791-81fe-4c455b0922e4"
display_name = "wh-finance-curated-prod"
collation_type = "Latin1_General_100_BIN2_UTF8"
created_date = "2026-07-10T18:32:00Z"
last_updated_time = "2026-07-10T18:32:00Z"
connection_string = <sensitive>
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` hangs or fails intermittently on a Warehouse read | Backing capacity is paused | Resume the capacity before retrying; consider a `postcondition` guard on the capacity data source per this suite's Region/Instance/Scope model convention |
| A no-op-looking `plan` on `configuration` unexpectedly shows "must be replaced" | Any change to `configuration.collation_type` — including a caller adding it for the first time to an already-applied Warehouse — is FORCE-NEW | Decide `configuration` at first apply; if a different collation is genuinely needed later, plan for and communicate the recreation, don't attempt to "fix" it in place |
| `terraform validate` rejects `configuration.collation_type` | The value isn't one of the two accepted enum values | Use only `Latin1_General_100_BIN2_UTF8` or `Latin1_General_100_CI_AS_KS_WS_SC_UTF8` |
| SPN-authenticated `apply` fails with an authorization error even though the plan looked correct | Tenant-level "Service principals can use Fabric APIs" setting not enabled, or the SPN isn't added to the workspace with Contributor+ | Confirm both with a Fabric tenant admin — this failure mode produces no Terraform-visible error that points at the real cause |
| A caller tries to set a `definition` variable on this module and gets an "argument not expected" error | `fabric_warehouse` has no `definition` argument — this module never modeled one | Use `terraform-fabric-lakehouse` (or another `definition`-carrying module) if payload-shaped content bootstrapping is genuinely needed |

---

## 🔗 Related Docs

- [`fabric_warehouse` provider resource docs](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/warehouse)
- [Service principals in Fabric Data Warehouse](https://learn.microsoft.com/fabric/data-warehouse/service-principals)
- [Roles in workspaces in Microsoft Fabric](https://learn.microsoft.com/fabric/fundamentals/roles-workspaces)
- [Identity support (service principal tenant setting)](https://learn.microsoft.com/rest/api/fabric/articles/identity-support)
- `terraform-fabric-workspace` (parent — `workspace_id`)
- `terraform-fabric-folder` (optional sibling — `folder_id`)
- `terraform-fabric-tag` (optional sibling — `tags`)
- `terraform-fabric-lakehouse` (sibling pattern-setter for the shared `workspace_id`/`folder_id`/`tags`/
 `timeouts` conventions this module reuses; not a source for the `definition` pattern, which this
 resource doesn't have)
- This module's `SCOPE.md`
