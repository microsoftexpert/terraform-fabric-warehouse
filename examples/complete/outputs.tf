output "warehouse_id" {
 value = module.warehouse.id
 description = "The created Warehouse's GUID."
}

output "collation_type" {
 value = module.warehouse.collation_type
 description = "The Warehouse's collation type, as reported by the provider."
}

output "connection_string" {
 value = module.warehouse.connection_string
 description = "SQL connection string (sensitive)."
 sensitive = true
}
