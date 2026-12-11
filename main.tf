variable "services" {
  description = "Fictional service names. Both fixtures contain the same names."
  type        = list(string)

  validation {
    condition     = length(distinct(var.services)) == length(var.services)
    error_message = "Service names must be unique."
  }
}

module "registry" {
  source   = "./modules/registry"
  services = var.services
}

output "service_ids" {
  description = "The local state-only object IDs keyed by service name."
  value       = module.registry.service_ids
}
