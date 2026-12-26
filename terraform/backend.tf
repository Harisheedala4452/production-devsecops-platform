# Remote state example — create bucket+lock table first
# then uncomment.
# terraform {
#   backend "s3" {
#     bucket         = "harish-tf-state-CHANGE-ME"
#     key            = "production-devsecops-platform/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-locks"
#     encrypt        = true
#   }
# }
