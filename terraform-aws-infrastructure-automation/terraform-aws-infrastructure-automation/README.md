# Terraform AWS Infrastructure Automation

Production-style, modular Terraform project that provisions a secure, highly
available **three-tier architecture** on AWS — web/load-balancing tier,
application tier, and database tier — fully automated with a CI/CD pipeline
via GitHub Actions.

## Architecture

```
                         Internet
                            │
                    ┌───────▼────────┐
                    │  Internet GW   │
                    └───────┬────────┘
                            │
                 ┌──────────▼───────────┐
                 │   Public Subnets     │   (2 AZs)
                 │  Application Load    │
                 │      Balancer        │
                 └──────────┬───────────┘
                            │
                 ┌──────────▼───────────┐
                 │  Private App Subnets │   (2 AZs)
                 │   Auto Scaling Group │
                 │     (EC2 + Nginx)    │
                 └──────────┬───────────┘
                            │
                 ┌──────────▼───────────┐
                 │  Private DB Subnets  │   (2 AZs)
                 │     RDS (MySQL)      │
                 └───────────────────────┘
```

- **Public tier:** Application Load Balancer across 2 public subnets
- **Application tier:** Auto Scaling Group of EC2 instances in private subnets, reachable only from the ALB, egress via a NAT Gateway
- **Database tier:** RDS instance in isolated private subnets, reachable only from the application tier
- **Security:** Layered security groups (ALB → App → DB), encrypted RDS storage, no public database access
- **CI/CD:** GitHub Actions workflow runs `fmt`, `validate`, and `plan` on every PR, and `apply` automatically on merge to `main`

## Repository Structure

```
.
├── main.tf                    # Root module wiring everything together
├── variables.tf                # Root input variables
├── outputs.tf                  # Root outputs (ALB DNS, RDS endpoint, etc.)
├── providers.tf                 # AWS provider + backend configuration
├── modules/
│   ├── vpc/                    # VPC, subnets (public/app/db), NAT, routing
│   ├── security/                # Security groups for each tier
│   ├── alb/                     # Application Load Balancer + target group
│   ├── asg/                     # Launch template + Auto Scaling Group
│   └── rds/                     # RDS instance + subnet group
├── environments/
│   ├── dev/terraform.tfvars     # Dev-sized environment config
│   └── prod/terraform.tfvars    # Prod-sized environment config
├── scripts/
│   └── user_data.sh             # EC2 bootstrap script (installs & configures Nginx)
└── .github/workflows/
    └── terraform.yml            # CI/CD pipeline (fmt → validate → plan → apply)
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- An AWS account with credentials configured (`aws configure`)
- An existing EC2 key pair (optional, only needed for SSH access)

## Usage

1. **Clone and initialize**

   ```bash
   git clone https://github.com/<your-username>/terraform-aws-infrastructure-automation.git
   cd terraform-aws-infrastructure-automation
   terraform init
   ```

2. **Set the database password** (never store this in a `.tfvars` file)

   ```bash
   export TF_VAR_db_password="your-strong-password-here"
   ```

3. **Review the plan**

   ```bash
   terraform plan -var-file="environments/dev/terraform.tfvars"
   ```

4. **Apply**

   ```bash
   terraform apply -var-file="environments/dev/terraform.tfvars"
   ```

5. **Destroy when done** (avoid unnecessary AWS charges)

   ```bash
   terraform destroy -var-file="environments/dev/terraform.tfvars"
   ```

## CI/CD Pipeline

The GitHub Actions workflow at `.github/workflows/terraform.yml`:

1. Checks formatting with `terraform fmt -check`
2. Validates configuration with `terraform validate`
3. Runs `terraform plan` on pull requests and posts the plan as a PR comment
4. Runs `terraform apply` automatically when changes are merged to `main`

To enable it, add these repository secrets in **Settings → Secrets and
variables → Actions**:

| Secret                  | Description                        |
|--------------------------|-------------------------------------|
| `AWS_ACCESS_KEY_ID`      | IAM user/role access key            |
| `AWS_SECRET_ACCESS_KEY`  | IAM user/role secret key            |
| `DB_PASSWORD`            | RDS master password                 |

## Customization

- Adjust instance sizing, scaling limits, and DB storage per environment in `environments/<env>/terraform.tfvars`
- Swap `db_engine` to `postgres` (and update the port in the security group) if you prefer PostgreSQL
- Add an HTTPS listener + ACM certificate on the ALB for production use
- Enable the S3 remote backend in `providers.tf` for team collaboration and state locking

## Security Notes

- Database credentials are never hardcoded — pass them via `TF_VAR_db_password` or a secrets manager
- RDS storage is encrypted at rest and not publicly accessible
- Security groups follow least-privilege: each tier only accepts traffic from the tier directly in front of it
- `.gitignore` excludes `.tfstate` files and variable files that could contain secrets

## License

MIT
