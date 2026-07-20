variable "display_name" {
 type = string
 description = <<-EOT
 The Warehouse display name. Required by the provider. Should encode environment and purpose
 (e.g. "wh-finance-curated-prod", "wh-claims-raw-dev") — naming convention and folder structure remain
 the primary governance surface for this resource, even though it also supports `tags` (see
 this suite's naming conventions).
 EOT

 validation {
 condition = length(var.display_name) > 0
 error_message = "display_name must not be empty."
 }
}

variable "description" {
 type = string
 default = null
 description = <<-EOT
 Optional Warehouse description. The provider's own default is an empty string (""); this module
 leaves it `null` (omitted) unless the caller supplies one. Use this free-text field for
 ownership/purpose context that would otherwise live in a tag, per this suite's naming conventions.
 EOT
}

variable "workspace_id" {
 type = string
 description = <<-EOT
 The GUID of the workspace this Warehouse belongs to. Consume from terraform-fabric-workspace's `id`
 output.
 EOT

 validation {
 condition = length(var.workspace_id) > 0
 error_message = "workspace_id must not be empty."
 }
}

variable "folder_id" {
 type = string
 default = null
 description = <<-EOT
 Optional folder GUID to nest this Warehouse under. Defaults to workspace-root placement (`null`) —
 the secure/least-surprise default per this suite's Secure-by-default convention. Explicitly supply a `folder_id`
 (typically `terraform-fabric-folder`'s `id` output) to place this Warehouse under a governed folder
 hierarchy.
 EOT
}

variable "configuration" {
 type = object({
 collation_type = string
 })
 default = null
 description = <<-EOT
 Optional Warehouse creation configuration.

 FORCE-NEW: any change to this object — including setting it on an existing Warehouse or changing
 `collation_type` — recreates the Warehouse; the provider does not support in-place mutation of this
 attribute. Leave `null` for the provider's own default collation behavior. Treat this as a
 create-time-only decision — see README § Architecture Notes / SCOPE.md § Provider gotchas before ever
 changing it on an applied Warehouse.

 Object shape:
 collation_type = string # REQUIRED when configuration is set — one of:
 # "Latin1_General_100_BIN2_UTF8"
 # "Latin1_General_100_CI_AS_KS_WS_SC_UTF8"
 EOT

 validation {
 condition = (var.configuration == null ||
 contains(["Latin1_General_100_BIN2_UTF8", "Latin1_General_100_CI_AS_KS_WS_SC_UTF8"],
 var.configuration.collation_type))
 error_message = "configuration.collation_type must be one of: Latin1_General_100_BIN2_UTF8, Latin1_General_100_CI_AS_KS_WS_SC_UTF8."
 }
}

variable "tags" {
 type = set(string)
 default = []
 description = <<-EOT
 Optional set of `fabric_tag` GUIDs to associate with this Warehouse (e.g.
 `fabric_tag.this["pii"].id` from terraform-fabric-tag, once authored). This is NOT a free-form
 key/value tag map — it is a closed reference-set of existing `fabric_tag` resource IDs, matching the
 provider's own `tags` argument name directly; see this suite's naming conventions and this module's
 SCOPE.md § Provider gotchas for the full discrepancy note (identical situation to
 terraform-fabric-lakehouse). Empty by default — naming convention and folder placement remain the
 primary governance surface.
 EOT
}

variable "timeouts" {
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
 description = <<-EOT
 Optional per-operation timeout overrides for `fabric_warehouse`. Each value is a duration string
 (e.g. "30m", "1h"). Omit any operation to use the provider's default.

 NOTE: in the live v1.12.0 schema, `timeouts` is a Plugin Framework nested Attribute on this resource,
 not a classic SDKv2 Block — main.tf assigns it directly with `=`, never a `dynamic "timeouts"` block,
 matching terraform-fabric-lakehouse's already-established resolution.
 EOT
}
