terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # حتة الخزنة اللي شرحناها عشان الدفتر (State File) ميروحش منك
  backend "s3" {
    bucket         = "mahmoud-selim-tf-state-bucket" # اسم الخزنة على AWS
    key            = "devops-lab/terraform.tfstate"   # اسم الفولدر وجواه الدفتر
    region         = "us-east-1"
    dynamodb_table = "terraform-lock-table"          # القفل عشان محدش يعدل معاك في نفس الوقت
  }
}

provider "aws" {
  region = var.aws_region
}