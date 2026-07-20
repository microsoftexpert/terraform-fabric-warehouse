# terraform-fabric-warehouse — main.tf
#
# A thin, total renderer over fabric_warehouse.this — the sole keystone resource in this standalone
# module. fabric_warehouse has NO `definition` argument (confirmed live schema, microsoft/fabric v1.12.0)
# — it is a plain property-shaped resource, unlike its lakehouse/notebook/data-pipeline siblings in this
# library. `configuration` and `timeouts` are Terraform Plugin Framework nested Attributes on this
# resource, not classic SDKv2 nested Blocks, so both are assigned directly with `=` below — never wrapped
# in a `dynamic` block. This mirrors terraform-fabric-lakehouse's already-established resolution of the same
# Attributes-vs-Block question.

resource "fabric_warehouse" "this" {
 display_name = var.display_name
 description = var.description
 workspace_id = var.workspace_id
 folder_id = var.folder_id

 configuration = var.configuration != null ? {
 collation_type = var.configuration.collation_type
 }: null

 tags = length(var.tags) > 0 ? var.tags: null

 timeouts = var.timeouts != null ? {
 create = var.timeouts.create
 read = var.timeouts.read
 update = var.timeouts.update
 delete = var.timeouts.delete
 }: null
}
