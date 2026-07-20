output "id" {
 value = fabric_warehouse.this.id
 description = "The GUID of this Warehouse. Primary output — consume as the workspace-scoped item id wherever a child resource needs to reference this Warehouse."
}

output "display_name" {
 value = fabric_warehouse.this.display_name
 description = "The Warehouse display name, as applied."
}

output "collation_type" {
 value = try(fabric_warehouse.this.properties.collation_type, null)
 description = "The Warehouse's collation type, as reported by the provider once created."
}

output "created_date" {
 value = try(fabric_warehouse.this.properties.created_date, null)
 description = "The date and time the Warehouse was created."
}

output "last_updated_time" {
 value = try(fabric_warehouse.this.properties.last_updated_time, null)
 description = "The date and time the Warehouse was last updated."
}

output "connection_string" {
 value = try(fabric_warehouse.this.properties.connection_string, null)
 description = "The SQL connection string for this Warehouse. Marked sensitive — credential-adjacent per this suite's Secure-by-default convention, even though it is not a bare secret on its own."
 sensitive = true
}
