variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short project name used in resource tags."
  type        = string
  default     = "jenkins-two-agent-lab"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the lab VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the subnet and instances (must belong to aws_region)."
  type        = string
  default     = "ap-south-1a"
}

variable "admin_cidr" {
  description = "Your public IPv4 address in CIDR notation, for example 203.0.113.10/32. Required."
  type        = string
  nullable    = false

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && can(regex("/32$", var.admin_cidr))
    error_message = "admin_cidr must be a single public IPv4 address with /32."
  }
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair in the selected AWS region. Required."
  type        = string
  nullable    = false
}

variable "master_instance_type" {
  description = "EC2 instance type for the Jenkins controller."
  type        = string
  default     = "t3.small"
}

variable "build_agent_instance_type" {
  description = "EC2 instance type for the build agent."
  type        = string
  default     = "t3.small"
}

variable "deploy_agent_instance_type" {
  description = "EC2 instance type for the deployment agent."
  type        = string
  default     = "t3.small"
}

variable "master_volume_size" {
  description = "Root gp3 EBS volume size in GiB for the master."
  type        = number
  default     = 20
  validation {
    condition     = var.master_volume_size >= 8
    error_message = "EBS root volume must be at least 8 GiB."
  }
}

variable "build_agent_volume_size" {
  description = "Root gp3 EBS volume size in GiB for the build agent."
  type        = number
  default     = 16
  validation {
    condition     = var.build_agent_volume_size >= 8
    error_message = "EBS root volume must be at least 8 GiB."
  }
}

variable "deploy_agent_volume_size" {
  description = "Root gp3 EBS volume size in GiB for the deploy agent."
  type        = number
  default     = 16
  validation {
    condition     = var.deploy_agent_volume_size >= 8
    error_message = "EBS root volume must be at least 8 GiB."
  }
}
