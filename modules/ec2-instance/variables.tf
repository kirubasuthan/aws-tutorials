# Root Variable: AMI ID
variable "ami_id" {
  # Explanation of the variable's role
  description = "The AMI ID to use for the EC2 instance (e.g., ami-xxxxxx)"
  # Required data type
  type        = string
}

# Root Variable: Instance Type
variable "instance_type" {
  # Hardware tier selection
  description = "The type of EC2 instance to create (e.g., t3.micro)"
  type        = string
  # Default fallback if the user doesn't provide a value
  default     = "t3.micro"
}

# Root Variable: Subnet ID
variable "subnet_id" {
  # Association with a specific network segment
  description = "The VPC Subnet ID where the instance will be launched"
  type        = string
}

# Root Variable: Key Name
variable "key_name" {
  # Optional link to a pre-existing AWS SSH key pair
  description = "The name of the AWS SSH key pair to use"
  type        = string
}

# Root Variable: Security Group List
variable "vpc_security_group_ids" {
  # List of external security groups to attach to the instance
  description = "A list of additional security group IDs to associate with the instance"
  type        = list(string)
  # Default to an empty list
  default     = []
}

# Root Variable: Public IP Toggle
variable "associate_public_ip_address" {
  # Controls whether the instance gets a routable public IP address
  description = "Whether to associate a public IP address with the instance"
  type        = bool
  # Default to false for security (standard practice)
  default     = false
}

# Root Variable: Resource Tags
variable "tags" {
  # Key-value pairs for metadata and cost tracking
  description = "A mapping of additional tags to assign to all resources"
  type        = map(string)
  # Default to an empty map
  default     = {}
}

# Root Variable: Instance Name
variable "instance_name" {
  # Used for the 'Name' tag and prefixing security resources
  description = "The human-readable name of the instance"
  type        = string
  # Generic default
  default     = "ec2-instance"
}

# Root Variable: Ingress Port List
variable "ingress_ports" {
  # List of numbers representing TCP ports to open in the new security group
  description = "A list of ports (e.g., [22, 80]) to open for ingress traffic"
  type        = list(number)
  default     = []
}

# Root Variable: VPC ID
variable "vpc_id" {
  # Target VPC for the security group creation
  description = "The ID of the VPC where the security group will be created"
  type        = string
  default     = null
}
