# Resource to define a Security Group for the EC2 instance
resource "aws_security_group" "this" {
  # Only create if the user has provided at least one ingress port to open
  count       = length(var.ingress_ports) > 0 ? 1 : 0
  # Name of the security group for identification in the AWS console
  name        = "${var.instance_name}-sg"
  # Short summary of what this security group is for
  description = "Security group for ${var.instance_name}"
  # The ID of the VPC where this group should reside
  vpc_id      = var.vpc_id

  # Dynamically generate ingress (inbound) rules based on the provided list of ports
  dynamic "ingress" {
    # Loops through the ingress_ports variable
    for_each = var.ingress_ports
    content {
      # Use the current port number for both start and end of the range
      from_port   = ingress.value
      to_port     = ingress.value
      # Use TCP protocol for these monitoring/management ports
      protocol    = "tcp"
      # Allow traffic from anywhere in the world (0.0.0.0/0)
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  # Default egress (outbound) rule: Allow all traffic to everywhere
  egress {
    # Range 0 to 0 with protocol "-1" implies all ports and all protocols
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    # Destination CIDR: Everywhere
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Add a Name tag for easier resource management
  tags = {
    Name = "${var.instance_name}-sg"
  }
}

# The primary EC2 Instance resource
resource "aws_instance" "this" {
  # The machine image ID to use (e.g., Amazon Linux 2)
  ami                         = var.ami_id
  # Hardware specifications (CPU, RAM)
  instance_type               = var.instance_type
  # The subnet where the instance will be launched
  subnet_id                   = var.subnet_id
  # Logical link to the key pair
  key_name                    = var.key_name
  # Attach security groups: Combine user-provided list with the locally created SG (if any)
  vpc_security_group_ids      = length(var.ingress_ports) > 0 ? concat(var.vpc_security_group_ids, [aws_security_group.this[0].id]) : var.vpc_security_group_ids
  # Explicitly request a public IP so we can connect to the instance via the internet
  associate_public_ip_address = var.associate_public_ip_address

  # Merge standard Name tag with any additional tags provided as a map
  tags = merge(
    {
      Name = var.instance_name
    },
    var.tags
  )
}
