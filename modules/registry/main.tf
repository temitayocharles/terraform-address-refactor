variable "services" {
  description = "Unique service names from the root module."
  type        = list(string)
}

resource "terraform_data" "service" {
  count = length(var.services)

  input            = var.services[count.index]
  triggers_replace = var.services[count.index]
}

output "service_ids" {
  description = "IDs keyed by name rather than by position."
  value       = { for service in terraform_data.service : service.input => service.id }
}
