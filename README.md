# Building a Scalable, Secure, and Highly Available AI Learning Website on AWS using Terraform

*(The architecture visualization / diagram is shown just above this title.)*

This project demonstrates how to deploy a **production-grade, scalable, and secure cloud architecture** for an AI Learning / WordPress-based platform using **AWS** and **Terraform**. The architecture includes:

* Highly Available **Application Load Balancer (ALB)**
* **Auto Scaling Group (ASG)** for EC2 instances
* **Multi-AZ RDS MySQL Database**
* **Public & Private Subnets** across multiple Availability Zones
* **Bastion Host** for secure SSH access
* **NAT Gateway**, **Internet Gateway**, **Route Tables**
* **Security Groups** and IAM configuration
* Complete **user-data scripts** for WordPress installation

---

## 📌 Architecture Diagram

*Add your architecture image below (replace the placeholder path).*

```
![AWS Architecture](architecture.png)
```
<img width="901" height="594" alt="architecture" src="https://github.com/user-attachments/assets/24693e36-dc3f-45d6-8dea-e451e7cbb88a" />

---

## 📁 Project Structure

```
├── alb.tf
├── autoscaling.tf
├── bastian.tf
├── bastion-userdata.sh
├── bastion-userdata2.sh
├── ec2.tf
├── igw.tf
├── main.tf
├── nat.tf
├── onlybastian.sh
├── private-subnet.tf
├── public-subnet.tf
├── rds.tf
├── routetable.tf
├── sg.tf
├── userdata-asg.sh
├── userdata3.sh
├── var.tf
├── var.txt
└── vpc.tf
```

Each file is modularized for clarity and production readiness.

---

## 🚀 Features of This Infrastructure

### **High Availability**

* The ALB distributes traffic across EC2 instances in multiple AZs.
* Auto Scaling Group automatically increases/decreases EC2 instances.

### **Security Best Practices**

* Bastion host in public subnet for secure EC2 access.
* Private subnets for application servers and database.
* Security groups with principle of least privilege.

### **Scalability & Performance**

* Auto scaling policies based on CPU.
* Separate subnets for NAT, Public, and Private workloads.

### **Database Reliability**

* RDS MySQL Multi-AZ deployment.

---

## ⚙️ Terraform Input Variables

All configurable values are located in `var.tf` or `var.txt`.
Examples include:

* VPC CIDR
* Subnet CIDRs
* Instance types
* Key pair name
* RDS details

---

## 🏗️ Terraform Deployment Steps

### **1️⃣ Install Terraform**

Download from: [https://developer.hashicorp.com/terraform](https://developer.hashicorp.com/terraform)

### **2️⃣ Initialize the Project**

```bash
tf init
```

### **3️⃣ Validate the Configuration**

```bash
tf validate
```

### **4️⃣ Preview the Infrastructure Changes**

```bash
tf plan -out=tfplan
```

### **5️⃣ Deploy the Infrastructure**

```bash
tf apply tfplan
```

### **6️⃣ Destroy the Infrastructure (when needed)**

```bash
tf destroy
```

---

## 🧩 User Data Scripts

This project includes several userdata scripts for:

* WordPress installation
* Apache/PHP setup
* Bastion configuration
* Auto scaling instance bootstrapping

Scripts are located in:

```
bastion-userdata.sh
bastion-userdata2.sh
userdata-asg.sh
userdata3.sh
```

---

## 🛠️ ALB + AutoScaling Support

Your `alb.tf` and `autoscaling.tf` files include:

* Target groups
* Listeners
* Launch templates
* Auto Scaling policies

---

## 🗄️ RDS Configuration

Your `rds.tf` provisions:

* MySQL RDS
* Multi-AZ setup
* DB Subnet Group
* Secure SG rules

---

## 🌐 Networking (VPC Architecture)

### Files used:

* `vpc.tf`
* `public-subnet.tf`
* `private-subnet.tf`
* `igw.tf`
* `nat.tf`
* `routetable.tf`

Network includes:

* 1 VPC
* Public & Private Subnets (Multi-AZ)
* Internet Gateway
* NAT Gateway
* Separate routing for public/private workloads

---

## 🔐 Security Groups

Defined in:

* `sg.tf`

Covers:

* ALB ingress
* EC2 private communication
* RDS restrictions
* Bastion SSH access

---

## 🧾 License

MIT License

---

## ✨ Author

**Abdullah**

LinkedIn: [https://linkedin.com/in/abdullah-abdul/](https://linkedin.com/in/abdullah-abdul/)
GitHub: [https://github.com/abdullah-abdu](https://github.com/abdullah-abdu)
