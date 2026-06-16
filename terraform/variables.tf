variable "aws_region" {
  description = "AWS region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name prefix for all resources"
  type        = string
  default     = "tasky"
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "tasky"
}

variable "db_username" {
  description = "PostgreSQL master username"
  type        = string
  default     = "tasky_admin"
  sensitive   = true
}

variable "db_password" {
  description = "PostgreSQL master password — set via TF_VAR_db_password env var"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.t3.micro"
}

variable "frontend_desired_count" {
  description = "Initial number of frontend ECS tasks"
  type        = number
  default     = 2
}

variable "backend_desired_count" {
  description = "Initial number of backend ECS tasks"
  type        = number
  default     = 2
}
