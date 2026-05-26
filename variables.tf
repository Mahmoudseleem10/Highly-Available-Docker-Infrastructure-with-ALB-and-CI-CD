variable "aws_region" {
  description = "AWS Region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 Instance type"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Name of the project to use in tags"
  type        = string
  default     = "highly-available-docker-infra"
}