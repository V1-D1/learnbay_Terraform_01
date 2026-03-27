output "ami_id" {
  value = data.aws_ami.name.id
}

output "instance_ids" {
  value = aws_instance.LBserver[*].id
}


output "instanceType" {
  value = var.instance_type
}