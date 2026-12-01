# 1. vpc 생성 버튼

resource "aws_vpc" "ai-cp2-07-vpc" {
    # 이름 태그
    tags = {
        Name = "ai-cp2-07-vpc"
    }
    #ipv4의 cidr 블록
}

# 2. subnet 생성
resource "aws_subnet" "public"{

}
# 3. IGW(게이트웨이) 생성
resource aws_internet_gateway" "public"{

}
#  routing table은 igw & subnet을 연결하므로 마지막

# 4. routing table 생성
reousrce "aws_route_table" "public"{

}
# 5. 연결
resource "aws_route_table_association" "public"{

}
# 생성은 resource 예약어를 사용.

