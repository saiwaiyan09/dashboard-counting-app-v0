# AWS Multi-Tier Infrastructure for Counting App
> A fully automated, Infrastructure-as-Code (IaC) deployment of a decoupled Dashboard and Counting service on AWS using Terraform.

## 🚀 Overview
This project demonstrates modern cloud-native practices by automating the provisioning of a secure, two-tier AWS environment. It hosts a microservice architecture consisting of a public-facing **Dashboard Service** and a secure, isolated **Counting Service**.

By managing the entire stack from networking (VPC, Subnets) to compute (EC2, Systemd) via **Terraform**, this project ensures a repeatable and documented infrastructure.

---

## 🏗 Architecture Highlights
* **Custom VPC:** Orchestrated with Public and Private subnets across defined CIDR blocks.
* **Network Isolation:** * The **Dashboard Service** sits in the public subnet to receive user traffic.
    * The **Counting Service** is hidden in a private subnet, reachable only by the Dashboard via private IP.
* **NAT Gateway:** Integrated to allow the private instance to download binary updates and dependencies without exposure to the public internet.
* **Dynamic Compute:** Uses AWS Data Sources to fetch the most recent **Ubuntu 20.04 LTS** AMI for deployment.
* **Bootstrap Automation:** Utilizes `user_data` scripts to automate the installation of binaries, environment variable injection, and `systemd` service lifecycle management.

---

## 🛠 Tech Stack
* **Infrastructure:** Terraform (HCL)
* **Cloud Provider:** AWS (EC2, VPC, IGW, NAT, EIP, Security Groups)
* **OS/Scripting:** Linux (Ubuntu 20.04), Bash
* **Application:** Golang-based microservices (HashiCorp Demo Services)

---

## ✨ Key DevOps Features
* **Decoupled Architecture:** Demonstrates internal service discovery logic by connecting the frontend to the backend via private networking.
* **Security Group Hardening:** Implements strict ingress/egress rules for SSH (Port 22) and application traffic (Ports 9002/9003).
* **Automated Key Management:** Programmatically generates and injects SSH keys for secure cross-instance access using `tls_private_key`.
* **Stateful Orchestration:** Uses Terraform `depends_on` to ensure the backend Counting service is healthy before the Dashboard attempts to connect.

---

## ⚙️ Installation & Usage

### 1. Prerequisites
* [Terraform](https://www.terraform.io/downloads) (>= 1.14) installed.
* AWS CLI configured with appropriate IAM permissions.

### 2. Deployment
```bash
# Initialize the Terraform providers
terraform init

# Preview the infrastructure changes
terraform plan

# Deploy the infrastructure to AWS
terraform apply -auto-approve