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
  vpc_id = aws_vpc.main.id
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
  for_each       = aws_subnet.public # 동적으로12개가 생성되어있음.
  subnet_id      = each.value.id     # 서브넷은 각각 (a,c)
  route_table_id = aws_route_table.public.id
}

# # 6. (X) eip
# resource "aws_eip" "private"{
#     for_each = local.azs
#     domain = "vpc"
#     tags={
#         Name = "${local.project}-nat-gw-${upper(each.key)}"
#     }
# }
# # 7. (X) nat gateway
# resource "aws_nat_gateway" "nat" {
#   for_each = local.azs # a존, c존 각각 nat할당
#   allocation_id = aws_eip.nat[each.key].id
#   subnet_id     = aws_subnet.public[each.key].id
#   tags = {
#     Name = "${local.project}-nat-gw-${upper(each.key)}"
#   }                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          `q kiiiiiiiiiiiiiqqq   MMMMMMMMMMMMMMMMMMMM  
#   depends_on = [ aws_internet_gateway.public ]
# # }
# # 8. private route table - nat (X), was(O)
# resource "aws_route_table" "app" { 
#     for_each = local.azs
#     tags= {
#     Name = "${local.project}-private-rt-${upper(each.key)}"
#   }
#   vpc_id = aws_vpc.main.id
#     #az 별로 라우트 테이블 nat 연결
#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_nat_gateway.nat[each.key].id # nat로 교체 
#   }
# }
# # 9. private route table association 
# resource "aws_route_table_association" "app" { # public -> private 이름 
#     for_each = aws_subnet.app
#   subnet_id      = each.value.id
#   route_table_id = aws_route_table.app[each.key].id
# }

# 10. private route table - rds/db 
# rds 인스턴스는 1개만 사용. 서브넷 2개 사용한다면
resource "aws_route_table" "db" {
  tags = {
    Name = "${local.project}-db-rt"
  }
  vpc_id = aws_vpc.main.id
}
# 11. private route table assocation
resource "aws_route_table_association" "db" {
  for_each       = aws_subnet.db
  subnet_id      = each.value.id
  route_table_id = aws_route_table.db.id
}

depends_on = {
  aws_internet_gateway
}