terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.38.0"
    }
  }
}


data "aws_ami" "name" {
  most_recent = true
  owners = ["amazon"]

  filter {
    name = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "LBserver" {
  count = local.total_instances
  ami = data.aws_ami.name.id
  instance_type = var.instance_type
  subnet_id = aws_subnet.public_subnet[count.index % length(var.azs)].id
  vpc_security_group_ids = [aws_security_group.ha-sg.id]
  tags = {
    Name = "LBserver-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    Name = "IGW"
  }
}

resource "aws_route_table" "public-rt" {
  vpc_id = aws_vpc.my-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
   
    tags = {
    Name = "public-rt"
  }

}

resource "aws_route_table_association" "public_assoc" {
  count = length(aws_subnet.public_subnet)
  subnet_id = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public-rt.id
}

resource "aws_security_group" "ha-sg" {
  name = "ha-sg"
  description = "Allow HTTP and HTTPS"
  vpc_id = aws_vpc.my-vpc.id

  ingress {
    description = "HTTP"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPs"
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "HA-SG"
  }
}

resource "aws_vpc" "my-vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "my-vpc"
  }
}

resource "aws_subnet" "public_subnet" {
  count = length(var.azs)
  vpc_id = aws_vpc.my-vpc.id
  cidr_block = cidrsubnet(aws_vpc.my-vpc.cidr_block,8,count.index)
  availability_zone = var.azs[count.index]
  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}

resource "random_id" "bucket_id" {
  byte_length = 4
}

resource "aws_s3_bucket" "ha-logs" {
  bucket = "ha-instance-logs-${random_id.bucket_id.hex}"
  
  tags = {
    Name = "HA-Logs"
  }
}