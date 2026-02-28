# VPC Variable: Primary CIDR
variable "vpc_cidr" {
  # The overarching IP range for the Virtual Private Cloud
  description = "CIDR block for the entire VPC (e.g., 10.0.0.0/16)"
  type        = string
  # Default value for quick deployments
  default     = "10.0.0.0/16"
}

# VPC Variable: Public Subnet CIDRs
variable "public_subnet_cidrs" {
  # List of IP ranges for public-facing subnets
  description = "A list of CIDR blocks for the public subnets"
  type        = list(string)
  # Standard recommendation: spread across AZs
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

# VPC Variable: Private Subnet CIDRs
variable "private_subnet_cidrs" {
  # List of IP ranges for backend subnets
  description = "A list of CIDR blocks for the private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

# VPC Variable: AZ List
variable "availability_zones" {
  # Physical AWS locations for fault tolerance
  description = "A list of AWS Availability Zones to spread the subnets across"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# VPC Variable: Resource Prefix Name
variable "vpc_name" {
  # Global name used to prefix all networking resources
  description = "The logical name for the VPC, used for resource tagging"
  type        = string
  default     = "main-vpc"
}
