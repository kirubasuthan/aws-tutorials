# AWS Terraform Infrastructure Workflow

This document provides a detailed explanation of the infrastructure deployed by this Terraform project and the manual steps required to interact with it.

## 🏗️ Architecture Overview

The project follows a modular design to create a secure and scalable AWS environment.

### 1. Networking (VPC Module)
- **VPC**: A dedicated Virtual Private Cloud (`10.0.0.0/16`).
- **Subnets**:
  - **Public Subnets**: Two subnets across different Availability Zones (AZs) for high availability. These are used for resources that need direct internet access (e.g., your EC2 hosts).
  - **Private Subnets**: Two subnets meant for backend resources that should not be directly reachable from the internet.
- **Connectivity**:
  - **Internet Gateway (IGW)**: Provides internet access for public subnets.
  - **NAT Gateway**: Allows resources in private subnets to reach the internet (for updates/downloads) without being exposed to incoming traffic.
  - **Route Tables**: Configured separately for public and private subnets to control traffic flow.

### 2. Compute (EC2 Module)
- **Instances**: Deploys a configurable number of EC2 instances (default: 2) into the public subnets.
- **Dynamic AMI**: Automatically fetches the latest **Amazon Linux 2** image for the current region.
- **Security Groups**: Automatically created per instance to allow:
  - **SSH (22)**: For remote administration.
  - **Grafana (3000)**: For the monitoring dashboard.
  - **Prometheus (9090)**: For the metrics server.
- **Bastion Host (Jump Box)**:
  - Deployed in a public subnet.
  - Acts as a secure gateway for administrative access.
  - Only port **22** (SSH) is open.


---

## 🔑 Automated SSH Key Management

We use a zero-manual-effort approach for SSH keys using Terraform providers:

1.  **Generation (`tls` provider)**: Terraform generates a 4096-bit RSA key pair during the planning/application phase.
2.  **Storage (`local` provider)**: The private key is automatically saved to `./keys/id_rsa`.
3.  **Deployment (`aws` provider)**: The public key is uploaded to AWS as an `aws_key_pair` and associated with all instances (Bastion and Monitoring hosts).

---

## 🚀 Deployment Workflow

1.  **Authentication**: Ensure your AWS CLI is logged in:
    ```powershell
    aws sso login
    # OR
    aws configure
    ```

2.  **Initialization**:
    ```powershell
    terraform init
    ```

3.  **Configuration**:
    Adjust the number of instances in `main.tf`:
    ```hcl
    variable "instance_count" {
      default = 2
    }
    ```

4.  **Application**:
    ```powershell
    terraform apply
    ```

---

## 🖥️ How to Connect (SSH Guide)

Once the deployment is complete, follow these steps to connect to your instances:

### 1. View the Connection List
Terraform will output a list of pre-formatted SSH commands. Run this if you missed it:
```powershell
terraform output ssh_bastion
terraform output ssh_via_bastion_commands
```

### 2. Set Permissions (Windows Only)
SSH requires the private key to have restricted permissions. If you get a "permissions too open" error, run this in PowerShell:
```powershell
icacls .\keys\id_rsa /inheritance:r
icacls .\keys\id_rsa /grant:r "$($env:USERNAME):(R)"
```

### 3. SSH Connectivity Options

#### Option A: Direct Connection (Quick)
Use this for a quick connection to a public instance:
```powershell
ssh -i keys/id_rsa ec2-user@<MONITORING_HOST_PUBLIC_IP>
```

#### Option B: Via Bastion Host (Secure / ProxyJump)
Use the Bastion host as a relay. This is the recommended workflow for management:
```powershell
ssh -i keys/id_rsa -J ec2-user@<BASTION_PUBLIC_IP> ec2-user@<MONITORING_HOST_PUBLIC_IP>
```
*The `-J` flag (ProxyJump) tells SSH to tunnel through the Bastion host automatically.*

---

## 📊 Monitoring Access

Since ports **3000** and **9090** are open, you can access your monitoring tools directly through your web browser using the public IPs provided in the outputs:

- **Grafana**: `http://<INSTANCE_PUBLIC_IP>:3000`
- **Prometheus**: `http://<INSTANCE_PUBLIC_IP>:9090`
