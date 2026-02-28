# Output: Instance ID
output "instance_id" {
  # Return the unique AWS ID of the created instance
  description = "The unique ID of the EC2 instance"
  value       = aws_instance.this.id
}

# Output: Public IP
output "public_ip" {
  # Return the public IP address (will be empty if not requested)
  description = "The public IP address assigned to the instance"
  value       = aws_instance.this.public_ip
}

# Output: Private IP
output "private_ip" {
  # Return the internal VPC IP address
  description = "The private IP address assigned to the instance"
  value       = aws_instance.this.private_ip
}

# Output: ARN (Amazon Resource Name)
output "arn" {
  # Return the full unique identifier used in IAM policies etc.
  description = "The full ARN of the instance"
  value       = aws_instance.this.arn
}
