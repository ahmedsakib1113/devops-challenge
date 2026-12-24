variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ssh_cidr" {
  description = "The only CIDR allowed to reach SSH, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be a valid IPv4 CIDR and must not be open to the whole internet."
  }
}

variable "ssh_public_key" {
  description = "Public key authorized for the admin user. SSH login is impossible if unset."
  type        = string
  default     = null
}

variable "admin_user" {
  description = "Non-root user with passwordless sudo."
  type        = string
  default     = "deploy"
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI. The default is a placeholder because nothing is launched."
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "VPC address range."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "Public subnet address range, inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}

variable "tags" {
  description = "Extra tags for every resource."
  type        = map(string)
  default     = {}
}
