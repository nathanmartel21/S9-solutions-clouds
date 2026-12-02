terraform {
  backend "s3" {
    bucket         = "terraform-state-w9e85"
    key            = "global/s3/student_15_16/network_rds.tfstate"
    region         = "eu-west-3"
    dynamodb_table = "terraform-up-and-running-locks"
    encrypt        = true
  }
}
