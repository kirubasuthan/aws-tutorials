# Terraform configuration block to define local settings and provider requirements
terraform {
  # Minimum version of Terraform required to run this configuration
  required_version = ">= 1.0"

  # List of providers required by this project
  required_providers {
    # AWS provider for interacting with Amazon Web Services
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
    # TLS provider to generate private/public key pairs
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0"
    }
    # Local provider to manage local files (like saving the private key)
    local = {
      source  = "hashicorp/local"
      version = ">= 2.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  # The region where resources will be deployed
  region = "us-east-1"
}

# Generate a new RSA Private Key for SSH access
resource "tls_private_key" "this" {
  # Use RSA algorithm for compatibility with AWS key pairs
  algorithm = "RSA"
  # 4096-bit bits for strong security
  rsa_bits  = 4096
}

# Save the generated Private Key to a local file for immediate use with SSH
resource "local_file" "private_key" {
  # The raw PEM content of the generated private key
  content         = tls_private_key.this.private_key_pem
  # Destination path: keys/id_rsa in the current project directory
  filename        = "${path.module}/keys/id_rsa"
  # Restricted permissions: Only the owner can read/write the file (required by SSH clients)
  file_permission = "0600"
}

# Root-level AWS Key Pair
# The name includes a hash of the public key. 
# Changing the key will change the name, forcing a replacement of all associated EC2 instances.
resource "aws_key_pair" "this" {
  key_name   = "key-${substr(md5(tls_private_key.this.public_key_openssh), 0, 8)}"
  public_key = tls_private_key.this.public_key_openssh
}

# Initialize the VPC module to set up the network backbone
module "vpc" {
  # Path to the VPC module source
  source = "./modules/vpc"

  # Logical name for the VPC
  vpc_name             = "monitoring-vpc"
  # Primary IP address range for the VPC
  vpc_cidr             = "10.0.0.0/16"
  # IP ranges for the public subnets (accessible from internet)
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  # IP ranges for the private subnets (no direct internet access)
  private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
}

# Dynamically fetch the latest Amazon Linux 2 AMI ID for the current region
data "aws_ami" "amazon_linux_2" {
  # Always get the absolute latest matching version
  most_recent = true
  # Only trust AMIs owned by Amazon
  owners      = ["amazon"]

  # Filter by name pattern to find Amazon Linux 2 (HVM, gp2)
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  # Ensure the AMI supports HVM (Hardware Virtual Machine) virtualization
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Variable to control the scale of the monitoring cluster
variable "instance_count" {
  # Plain English description of the variable purpose
  description = "Number of EC2 instances to create"
  # Enforce number type to prevent errors
  type        = number
  # Default to 2 instances if not specified
  default     = 2
}

# Deploy the Bastion Host (Jump Box) for secure management
module "bastion" {
  # Path to the generic EC2 instance module
  source = "./modules/ec2-instance"

  # Use the dynamically fetched AMI ID
  ami_id        = data.aws_ami.amazon_linux_2.id
  # Smallest instance type to save costs
  instance_type = "t3.micro"
  
  # Deploy in the first public subnet for internet egress/ingress
  subnet_id     = module.vpc.public_subnet_ids[0]
  # Associate with the created VPC
  vpc_id        = module.vpc.vpc_id
  # Human-friendly name for labeling
  instance_name = "bastion-host"
  
  # Pass the root-managed key pair name
  key_name = aws_key_pair.this.key_name
  
  # Security configuration: Only open port 22 for SSH management
  ingress_ports = [22]
  
  # Assign a public IP so we can connect to it from our local machine
  associate_public_ip_address = true

  # Resource tagging for organization
  tags = {
    Environment = "ops"
    Role        = "bastion"
  }
}

# Deploy a cluster of Monitoring Hosts using the same module
module "ec2_instance" {
  # Create 'n' instances based on the instance_count variable
  count  = var.instance_count
  # Reuse the generic EC2 instance module
  source = "./modules/ec2-instance"

  # Use the same dynamically fetched AMI
  ami_id        = data.aws_ami.amazon_linux_2.id
  # Standard small instance type
  instance_type = "t3.micro"
  
  # Distribute instances across available public subnets using modulo math
  # This ensures high availability if one AZ fails
  subnet_id     = module.vpc.public_subnet_ids[count.index % length(module.vpc.public_subnet_ids)]
  # Associate with the central VPC
  vpc_id        = module.vpc.vpc_id
  # Unique name using the instance index (e.g., monitoring-host-1)
  instance_name = "monitoring-host-${count.index + 1}"
  
  # Pass the root-managed key pair name
  key_name = aws_key_pair.this.key_name
  
  # Open ports: 22 (SSH), 3000 (Grafana), 9090 (Prometheus)
  ingress_ports = [22, 3000, 9090]
  
  # Assign public IPs for accessibility (required since we're in public subnets)
  associate_public_ip_address = true

  # Custom tagging
  tags = {
    Environment = "dev"
    Project     = "monitoring"
  }
}

# Output the unique ID of the created VPC for reference
output "vpc_id" {
  value = module.vpc.vpc_id
}

# Output the public IP of the Bastion Host
output "bastion_public_ip" {
  value = module.bastion.public_ip
}

# Output a list of public IPs for all created monitoring hosts (Splat syntax)
output "monitoring_instance_public_ips" {
  description = "Public IPs of the monitoring hosts"
  value       = module.ec2_instance[*].public_ip
}

# Print a ready-to-use SSH command for the Bastion host
output "ssh_bastion" {
  value = "ssh -i keys/id_rsa ec2-user@${module.bastion.public_ip}"
}

# Generate a list of ProxyJump commands for all monitoring hosts
output "ssh_via_bastion_commands" {
  description = "Commands to connect to hosts via Bastion using ProxyJump"
  # Loops through each monitoring host IP to build a secure tunnel command through the Bastion
  value       = [for ip in module.ec2_instance[*].public_ip : "ssh -i keys/id_rsa -J ec2-user@${module.bastion.public_ip} ec2-user@${ip}"]
}
