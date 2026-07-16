aws_region   = "us-east-1"
project_name = "three-tier-app"
environment  = "prod"

vpc_cidr             = "10.1.0.0/16"
azs                  = ["us-east-1a", "us-east-1b"]
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
app_subnet_cidrs     = ["10.1.11.0/24", "10.1.12.0/24"]
db_subnet_cidrs      = ["10.1.21.0/24", "10.1.22.0/24"]

instance_type        = "t3.small"
asg_min_size         = 2
asg_max_size          = 6
asg_desired_capacity  = 2

db_engine            = "mysql"
db_engine_version    = "8.0"
db_instance_class    = "db.t3.small"
db_allocated_storage = 50
db_name              = "appdb"
db_username          = "admin"
# db_password should be supplied via TF_VAR_db_password env var or a secrets manager
# NEVER commit real credentials to this file
