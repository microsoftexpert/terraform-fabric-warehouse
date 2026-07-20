variable "workspace_id" {
 type = string
 description = "The GUID of the workspace this example Warehouse is created in. Supply terraform-fabric-workspace's `id` output."
}

variable "folder_id" {
 type = string
 description = "The GUID of the governed folder to nest this Warehouse under. Supply terraform-fabric-folder's `id` output."
}

variable "finance_tag_id" {
 type = string
 description = "The GUID of the pre-existing fabric_tag resource marking finance-governed content. Supply terraform-fabric-tag's `id` output for the relevant tag."
}
