variable "ami" {
  type = string
  description = "ami id of an instance"
}

variable "instance_type" {
  type = string
  description = "instance type of an instance"
  default = "t2.micro"
}

variable "azs" {
  type = list(string)
  description = "azs to deploy ec2"
  default = ["ap-south-1a","ap-south-1b"]

}

variable "num_instances_per_az" {
  type = number
  default = 1
  description = "no of azs per instance"
}

locals {
  total_instances = length(var.azs) * var.num_instances_per_az
}