###########################
# VPC 및 관련 리소스 구성
###########################

# 1. vpc
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${local.project}-vpc"
  }
}
# 2. subnet
## 2-1. public alb/nat(x) subnet    - alb, nat gateway(x) : readme.md 참고. alb : 로드밸런서
resource "aws_subnet" "public" {
  # 반복 세팅 => cidr 블록 n개 준비 -> multi az, tag 순서대로 세팅되게 구성
  for_each          = local.public_subnets
  availability_zone = local.azs[each.key]
  tags = {
    Name = "${local.project}-public-${upper(each.key)}"
  }
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true
}
## 2-2. private [application] subnet- web, internal alb, was
resource "aws_subnet" "app" {
  for_each          = local.app_subnets
  availability_zone = local.azs[each.key]
  tags = {
    Name = "${local.project}-app-${upper(each.key)}"
  }
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = false # private
}
## 2-3. private [db/rds] subnet     - rds/web
resource "aws_subnet" "db" {
  for_each          = local.db_subnets
  availability_zone = local.azs[each.key]
  tags = {
    Name = "${local.project}-db-${upper(each.key)}"
  }
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = false # private
}

# 3. public igw 

# 4. public route table

# 5. public route table association

# 6. (X) eip

# 7. (X) nat gateway

# 8. private route table - nat (X), was(O)

# 9. private route table association 

# 10. private route table - rds/db 

# 11. private route table assocation