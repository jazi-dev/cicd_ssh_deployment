data "aws_vpc" "default" {
  default = true
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "${var.project_name}-app"
}

module "ec2" {
  source = "./modules/ec2"

  project_name       = var.project_name
  instance_type      = var.instance_type
  vpc_id             = data.aws_vpc.default.id
  subnet_id = data.aws_subnets.default.ids[0]
  ecr_repository_arn = module.ecr.repository_arn
  ssh_public_key     = var.ssh_public_key
  ssh_allowed_cidr   = var.ssh_allowed_cidr
  user_data          = file("${path.module}/user_data.sh")
}
