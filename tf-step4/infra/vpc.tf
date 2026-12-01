# 1. vpc 생성 : tf-step3 vpc.cf에서 복붙.
resource "aws_vpc" "ai-cp2-07-vpc" {
  # 이름 태그
  tags = {
    Name = "ai-cp2-07-vpc"
  }
  #ipv4의 cidr 블록, 앞에서부터 16비트 고정 => 제약 사항 부여
  cidr_block = "10.0.0.0/16"
  # 구성상 설정
  enable_dns_hostnames = true
  enable_dns_support   = true
}
#-----------------------------------------------------
# 2. public subnet 생성
resource "aws_subnet" "public" {
  tags = {
    Name = "ai-cp2-07-public-subnet"
  }
  vpc_id                  = aws_vpc.ai-cp2-07-vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true
}
# 3. internet gateway 생성
resource "aws_internet_gateway" "public" {
  tags = {
    Name = "ai-cp2-07-igw"
  }
  # vpc 설정
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
}
# 4. route table 생성 (igw와 route table 연결)
resource "aws_route_table" "public" {
    tags = {
    Name = "ai-cp2-07-public-rt"
  }
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
  route {
    cidr_block = "0.0.0.0/0"                    
    gateway_id = aws_internet_gateway.public.id 
  }
}
# 5. route table 과 public subnet 연결
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

#------------------------------------------------------------------
# 6. private subnet 생성 : public 에서 private로 이름만 변경
resource "aws_subnet" "private" {
  tags = {
    Name = "ai-cp2-07-private-subnet"
  }
  vpc_id            = aws_vpc.ai-cp2-07-vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-northeast-2a"
  #map_public_ip_on_launch = true -> 제외됨
}
# 7. Nat용 EIP 생성
resource "aws_eip" "private" {
  domain = "vpc"
  tags = {
    Name = "ai-cp2-07-nat-eip"
  }
}
# 8. Nat gateway 생성 (1회성으로만 실습)
resource "aws_nat_gateway" "private" {
  tags = {
    Name = "ai-cp2-07-nat-gw"
  }
  # was/db => EIP => nat => igw => 인터넷
  # EIP 할당 (nat 에서 직접 연결함)
  allocation_id = aws_eip.private.id
  # 서브넷 연결
  subnet_id = aws_subnet.public.id
  # 명시적 의존성 표기 -> IGW 가 선행적으로 생성 된 후 진행. 시스템적으로 먼저 생성되어야 함
  # NAT의 pull 행위는 IGW를 통해서 외부 인터넷으로 전달됨
  # IGW가 그래서 먼저 구성되어야 함
  depends_on = [
    aws_internet_gateway.public
  ]
}
# 9. route table (nat와 route table 연결)
resource "aws_route_table" "private" {      # 이름 변경 public -> private
    tags = {
    Name = "ai-cp2-07-private-rt"           # 이름변경 public -> private
  }
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
  route {
    cidr_block = "0.0.0.0/0"                    
    gateway_id = aws_nat_gateway.private.id  # nat로 교체 
  }
}
# 10. route table과 private subnet 연결
resource "aws_route_table_association" "private" { # public -> private 이름 변경
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
#--------------------------------------------------------------