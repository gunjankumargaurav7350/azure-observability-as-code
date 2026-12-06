output "log_analytics_ids" {
  description = "Map of Log Analytics Workspace Resource IDs"
  value       = { for k, m in module.log_analytics : k => m.workspace_id }
}

output "action_group_ids" {
  description = "Map of provisioned Action Group IDs by set"
  value       = { for k, m in module.action_groups : k => m.action_group_ids }
}

output "grafana_endpoints" {
  description = "Map of Azure Managed Grafana Dashboard URLs"
  value       = { for k, m in module.grafana : k => m.grafana_endpoint }
}
