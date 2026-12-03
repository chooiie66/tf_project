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
resource "aws_internet_gateway" "public" {
  tags = {
    Name = "${local.project}-igw"
  }
  # vpc 설정
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
}
# 4. public route table
resource "aws_route_table" "public" {
  tags = {
    Name = "ai-cp2-07-public-rt"
  }
  vpc_id = aws_vpc.main.id 
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public.id
  }
}
# 5. public route table association
resource "aws_route_table_association" "public" {
    # public 서브넷이 az 지원으로 2개로 변경되었음 -> 대응
    for_each     = aws_subnet.public    # 동적으로12개가 생성되어있음.
  subnet_id      = each.value.id        # 서브넷은 각각 (a,c)
  route_table_id = aws_route_table.public.id
}
# 6. (X) eip

# 7. (X) nat gateway

# 8. private route table - nat (X), was(O)

# 9. private route table association 

# 10. private route table - rds/db 

# 11. private route table assocation