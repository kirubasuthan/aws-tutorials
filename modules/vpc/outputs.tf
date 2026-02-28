# Output: VPC ID
output "vpc_id" {
  # Provides the unique ID of the created VPC to other modules
  description = "The unique ID of the created AWS VPC"
  value       = aws_vpc.this.id
}

# Output: Public Subnet ID List
output "public_subnet_ids" {
  # Provides a list of IDs for all public subnets created
  description = "A list containing the unique IDs of all public subnets"
  value       = aws_subnet.public[*].id
}

# Output: Private Subnet ID List
output "private_subnet_ids" {
  # Provides a list of IDs for all private subnets created
  description = "A list containing the unique IDs of all private subnets"
  value       = aws_subnet.private[*].id
}
