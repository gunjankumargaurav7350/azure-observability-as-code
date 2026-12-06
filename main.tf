module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = merge(var.tags, each.value.tags)
}

module "log_analytics" {
  source   = "./modules/log_analytics"
  for_each = var.log_analytics_workspaces

  workspace_name      = each.key
  resource_group_name = module.resource_groups[each.value.rg_key].name
  location            = coalesce(each.value.location, module.resource_groups[each.value.rg_key].location)
  retention_in_days   = each.value.retention_in_days
  tags                = var.tags
}

module "action_groups" {
  source   = "./modules/action_groups"
  for_each = var.action_group_sets

  resource_group_name = module.resource_groups[each.value.rg_key].name
  action_groups       = each.value.action_groups
  tags                = var.tags
}

module "activity_alerts" {
  source   = "./modules/activity_alerts"
  for_each = var.activity_alert_sets

  resource_group_name = module.resource_groups[each.value.rg_key].name
  scopes              = [module.resource_groups[each.value.rg_key].id]
  action_group_id     = module.action_groups[each.value.action_group_set_key].action_group_ids[each.value.action_group_key]
  activity_alerts     = each.value.activity_alerts
  tags                = var.tags
}

module "grafana" {
  source   = "./modules/grafana"
  for_each = var.grafana_instances

  grafana_name        = each.key
  resource_group_name = module.resource_groups[each.value.rg_key].name
  location            = coalesce(each.value.location, module.resource_groups[each.value.rg_key].location)
  tags                = var.tags
}
