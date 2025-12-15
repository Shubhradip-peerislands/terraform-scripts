locals {
  tags = {
  Environment = var.Environment
  Owner       = "enterprise.devops@SGSCO.com"
  CreatedBy   = "Terraform"
  CreatedOn   = timestamp()
  project     = "Enterprise-Devops"
  Application = "BuildAgents"
  Team        = "Devops"
  }
}