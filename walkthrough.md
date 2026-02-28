AWS EC2 Terraform Module Walkthrough
Reusable Terraform module for deploying AWS EC2 instances, along with a root configuration to demonstrate its usage.

[VPC Module]
modules/vpc/ which includes:

VPC & Subnets: Created public and private subnets across two availability zones.

Gateways: Configured an Internet Gateway for public access and a NAT Gateway for private subnet outbound traffic.

Routing: Set up separate route tables for public and private subnets with appropriate gateway associations.

[RSA Key Generation]
Generated a 4096-bit RSA key pair in the keys/ directory for secure SSH access.

[EC2 Module & Instances]
Module: Support dynamic security groups and SSH key pairs.
Instances: Deployed two EC2 instances into separate public subnets for high availability.
Security: Opened ports 22 (SSH), 3000 (Grafana), and 9090 (Prometheus) for monitoring.
[Root Configuration]
main.tf: Integrates the VPC and EC2 modules, defining the complete infrastructure topology.

How to Use
Authentication: Ensure you have run aws sso login or aws configure.
Initialization: Run terraform init.
Deployment: Run terraform apply to create the entire stack.
Access: Use the ssh_command_host_1 or ssh_command_host_2 outputs to connect.