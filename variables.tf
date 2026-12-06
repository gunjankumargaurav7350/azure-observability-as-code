variable "environment" {
  type        = string
  description = "Deployment environment label."
  default     = "prod"
}

variable "location" {
  type        = string
  description = "Primary Azure region."
  default     = "eastus"
}

variable "tags" {
  type        = map(string)
  description = "Common resource tags."
  default = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Architect   = "Gunjan Kumar Gaurav"
    Tier        = "Observability-Mesh"
  }
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
    tags     = optional(map(string), {})
  }))
  description = "Resource groups managed via for_each."
  default = {
    "rg-prod-observability" = {}
  }
}

variable "log_analytics_workspaces" {
  type = map(object({
    rg_key            = string
    location          = optional(string)
    retention_in_days = optional(number, 90)
  }))
  description = "Central Log Analytics workspaces managed via for_each."
  default = {
    "log-prod-central01" = {
      rg_key            = "rg-prod-observability"
      retention_in_days = 90
    }
  }
}

variable "action_group_sets" {
  type = map(object({
    rg_key = string
    action_groups = map(object({
      short_name = string
      email_receivers = optional(list(object({
        name          = string
        email_address = string
      })), [])
      webhook_receivers = optional(list(object({
        name        = string
        service_uri = string
      })), [])
    }))
  }))
  description = "Notification action group sets managed via for_each."
  default = {
    "core-alerts" = {
      rg_key = "rg-prod-observability"
      action_groups = {
        "ag-devsecops-critical" = {
          short_name = "DevSecCrit"
          email_receivers = [
            {
              name          = "Lead-DevOps-Engineer"
              email_address = "gunjankumargaurav7@gmail.com"
            }
          ]
          webhook_receivers = [
            {
              name        = "PagerDuty-Integration"
              service_uri = "https://events.pagerduty.com/v2/enqueue"
            }
          ]
        }
        "ag-security-team" = {
          short_name = "SecTeam"
          email_receivers = [
            {
              name          = "SecOps-Center"
              email_address = "gunjankumargaurav7@gmail.com"
            }
          ]
        }
      }
    }
  }
}

variable "activity_alert_sets" {
  type = map(object({
    rg_key               = string
    action_group_set_key = string
    action_group_key     = string
    activity_alerts = map(object({
      description    = string
      category       = string
      operation_name = optional(string)
      level          = optional(string, "Informational")
    }))
  }))
  description = "Security activity log alert sets managed via for_each."
  default = {
    "security-audit" = {
      rg_key               = "rg-prod-observability"
      action_group_set_key = "core-alerts"
      action_group_key     = "ag-devsecops-critical"
      activity_alerts = {
        "alert-nsg-rule-deleted" = {
          description    = "Detects deletion of any network security group rule in the landing zone"
          category       = "Administrative"
          operation_name = "Microsoft.Network/networkSecurityGroups/securityRules/delete"
          level          = "Warning"
        }
        "alert-rbac-role-assigned" = {
          description    = "Detects elevated privilege role assignments"
          category       = "Administrative"
          operation_name = "Microsoft.Authorization/roleAssignments/write"
          level          = "Informational"
        }
      }
    }
  }
}

variable "grafana_instances" {
  type = map(object({
    rg_key   = string
    location = optional(string)
  }))
  description = "Azure Managed Grafana instances managed via for_each."
  default = {
    "amg-prod-sre01" = {
      rg_key = "rg-prod-observability"
    }
  }
}
