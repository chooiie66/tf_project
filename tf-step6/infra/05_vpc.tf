#----------------------------------
# VPC
#----------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${local.cluster_name}-vpc"
  }
}


#----------------------------------
# IGW
#----------------------------------
resource "aws_internet_gateway" "public" {
  tags = {
    Name = "${local.cluster_name}-igw"
  }
  # vpc 설정
  vpc_id = aws_vpc.main.id
}


#----------------------------------
# Subnet
#----------------------------------
resource "aws_subnet" "public" {
    #멀티az (2개)
  for_each          = local.public_subnet
  availability_zone = each.value.az
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true
  tags = {
    Name = "${local.cluster_name}-public-${upper(each.key)}"
    # 커스텀 표시 => 쿠버네티스 식별
    "kubernetes.io/role.elb"="1"
  }
  
}
resource "aws_subnet" "app" {
  for_each          = local.public_subnet
  availability_zone = each.value.az
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true
  tags = {
    Name = "${local.cluster_name}-app-${upper(each.key)}"
  }
}
resource "aws_subnet" "db" {
  for_each          = local.db_subnets
  availability_zone = each.value.az
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true
  tags = {
    Name = "${local.cluster_name}-db-${upper(each.key)}"
  }
}

#----------------------------------
# nat gateway
#----------------------------------





#----------------------------------
# routing table/association
#----------------------------------