# examples/complete — Warehouse with an explicit collation_type, explicit folder_id placement, and
# tags. Demonstrates:
# - configuration.collation_type = "Latin1_General_100_BIN2_UTF8" (FORCE-NEW if ever changed later —
# see README § Architecture Notes / SCOPE.md § Provider gotchas)
# - explicit folder_id (governed "curated/" folder) instead of workspace-root placement
# - tags referencing a pre-existing fabric_tag resource
#
# fabric_warehouse has no `definition` argument (confirmed live schema, v1.12.0) — unlike
# terraform-fabric-lakehouse, there is no definition map to demonstrate here.

module "warehouse" {
 source = "../.."

 display_name = "wh-finance-curated-prod"
 description = "Curated finance Warehouse (prod). Owner: Finance Data Engineering."
 workspace_id = var.workspace_id
 folder_id = var.folder_id

 configuration = {
 collation_type = "Latin1_General_100_BIN2_UTF8"
 }

 tags = [var.finance_tag_id]
}
