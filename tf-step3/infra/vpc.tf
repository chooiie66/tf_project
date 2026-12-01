# 1. vpc 생성 버튼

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

# 2. subnet 생성
resource "aws_subnet" "public"{
    # Name 태그 지정
    tags= {
        Name= "ai-cp2-07-public-subnet"
    }
    # 암묵적 의존성 -> 서브넷은 반드시 VPC 소속 -> VPC 먼저 생성되어야 함.
    vpc_id = aws_vpc.ai-cp2-07-vpc.id   
    # CIDR 가용영역 설정, VPC 보다 작게 구성해야 함. 10.0.1 고정하겠다 하면? : /24 -> IP는 총 256개 가능
    cidr_block = "10.0.1.0/24"
    # 가용영역(AZ) 지정 (리전+ a|b|c|d)  a동으로 지정 (설정) -> 서브넷 1세트만 만들겠다 의도.
    availability_zone = "ap-northeast-2a"
    # public IP  할당될 수 있음 -> map 형태로 관리 
    map_public_ip_on_launch = true
}
# 3. IGW(게이트웨이) 생성
resource "aws_internet_gateway" "public"{
    tags = {
        Name = "ai-cp2-07-igw"
    }
    # vpc 설정
    vpc_id = aws_vpc.ai-cp2-07-vpc.id
}
# #  routing table은 igw & subnet을 연결하므로 마지막
# 4. routing table 생성
resource "aws_route_table" "public"{
    # Name 태그
    tags = {
      Name = "ai-cp2-07-public-rt"
    }
    # vpc 설정
    vpc_id = aws_vpc.ai-cp2-07-vpc.id
    # 라우트 정보 (IGW <-> 라우트 테이블 연결)
    route {
        cidr_block  = "0.0.0.0/0"    # 모든 대역폭
        gateway_id  = aws_internet_gateway.public.id # IGW 설정
    }
}
# # 5. 연결 생성 ( 퍼블릭 서브넷 <-> 라우팅 테이블 연결)
resource "aws_route_table_association" "public"{
    subnet_id = aws_subnet.public.id
    route_table_id = aws_route_table.public.id
}   
# # 생성은 resource 예약어를 사용.
