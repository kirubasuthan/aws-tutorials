# AWS EC2 Instance Terraform Module

This module simplifies the creation of AWS EC2 instances.

## Usage

```hcl
module "ec2_instance" {
  source = "./modules/ec2-instance"

  ami_id        = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
  subnet_id     = "subnet-12345678"
  instance_name = "example-instance"

  tags = {
    Environment = "prod"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| ami_id | The AMI ID to use for the EC2 instance | `string` | n/a | yes |
| instance_type | The type of EC2 instance to create | `string` | `"t3.micro"` | no |
| subnet_id | The VPC Subnet ID to launch in | `string` | n/a | yes |
| key_name | The name of the key pair to use | `string` | `null` | no |
| vpc_security_group_ids | A list of security group IDs | `list(string)` | `[]` | no |
| associate_public_ip_address | Associate a public IP | `bool` | `false` | no |
| tags | A mapping of tags | `map(string)` | `{}` | no |
| instance_name | The name of the instance | `string` | `"ec2-instance"` | no |

## Outputs

| Name | Description |
|------|-------------|
| instance_id | The ID of the EC2 instance |
| public_ip | The public IP address |
| private_ip | The private IP address |
| arn | The ARN of the instance |
