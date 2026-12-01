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
-----------------------------------------------------
# 2. public subnet 생성
resource "aws_subnet" "public" {
  tags = {
    Name = "ai-cp2-07-public-subnet"
  }
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-northeast-2a"
  map_public_ip_on_launch = true
}
# 3. internet gateway 생성

# 4. route table 생성 (igw와 route table 연결)

# 5. route table 과 public subnet 연결
------------------------------------------------------------------
# 6. private subnet 생성 : public 에서 private로 이름만 변경
resource "aws_subnet" "private" {
  tags = {
    Name = "ai-cp2-07-private-subnet"
  }
  vpc_id = aws_vpc.ai-cp2-07-vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "ap-northeast-2a"
  #map_public_ip_on_launch = true -> 제외됨
}
# 7. Nat용 EIP 생성

# 8. Nat gateway 생성 

# 9. route table (nat와 route table 연결)

# 10. route table과 private subnet 연결
--------------------------------------------------------------