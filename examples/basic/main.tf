# examples/basic — a plain Warehouse, no configuration override, workspace root placement. Matches the
# provider's own default-collation example, wired through the module's secure defaults: folder_id
# defaults to workspace root, configuration defaults to null (provider default collation), tags
# defaults to [].

module "warehouse" {
 source = "../.."

 display_name = "wh-claims-raw-dev"
 description = "Raw claims Warehouse (dev). Owner: Data Engineering."
 workspace_id = var.workspace_id
}
