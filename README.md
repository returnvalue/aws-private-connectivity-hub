# AWS Private Connectivity Hub (Terraform)

This repository demonstrates a production-grade secure networking architecture provisioned using **Terraform**. It follows the **Private Connectivity Hub Pattern**, a foundational security requirement for the AWS Certified Solutions Architect - Associate (SAA-C03) exam.

## 🏗️ Architecture Overview

The infrastructure is designed to provide a "locked-down" environment where resources in private subnets can securely communicate with the internet and other AWS services without being exposed to inbound threats. The architecture consists of:

1.  **Isolated Network:** A VPC with distinct **Public** and **Private** subnets, ensuring that the application tier has no direct path to the internet.
2.  **Controlled Egress:** A **NAT Gateway** located in the public subnet, allowing private instances to initiate outbound requests (e.g., for patching) while remaining invisible to external scanners.
3.  **Private Service Access:** **VPC Endpoints** that enable private communication with AWS services over the AWS global network:
    - **Gateway Endpoint:** Direct, high-speed access to **Amazon S3**.
    - **Interface Endpoint (PrivateLink):** Secure, private connectivity to the **Amazon EC2 API**.
4.  **Network Security:** Granular **Security Group** rules that govern traffic to the private endpoints via HTTPS (Port 443).

## 🛠️ SAA-C03 Design Patterns Covered

- **Design Secure Architectures (Domain 2):** 
    - **Network Isolation:** Resources are sequestered in private subnets with zero direct inbound internet paths.
    - **AWS PrivateLink:** Uses Interface Endpoints to ensure that management traffic never traverses the public internet.
- **Design High-Performing Architectures (Domain 3):** Gateway Endpoints provide a more direct, lower-latency path to S3 than a NAT Gateway or Internet Gateway.
- **Design Cost-Optimized Architectures (Domain 4):** Using Gateway Endpoints for S3 reduces data processing costs compared to sending that same traffic through a NAT Gateway.

## 🚀 Technical Components

- **Networking:** VPC with Public/Private segmentation and NAT Gateway egress.
- **Privacy:** S3 Gateway Endpoint and EC2 Interface Endpoint integration.
- **Security:** Granular VPC Endpoint Security Groups and Routing Logic.
- **Infrastructure as Code:** 100% automated via Terraform with a state-managed lifecycle.

## 💻 Local Development

This project is optimized for testing using **LocalStack**.

### Prerequisites
- [Terraform](https://www.terraform.io/downloads)
- [Docker](https://www.docker.com/products/docker-desktop)
- [LocalStack](https://localstack.cloud/)

### Deployment
1. Start LocalStack: `docker compose up -d`
2. Initialize Terraform: `terraform init`
3. Deploy Infrastructure: `terraform apply -auto-approve`
