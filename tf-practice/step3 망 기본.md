# 목표 - 네트워크 구성
    - 임의의 VPC 구성
    - 임의의 Subnet 구성
    - Gateway 구성
    - Network 구성

# VPC를 통해 public, private 구분 가능

# VPC
    - AWS 안에 개인/기업이 직접 만드는 사설 네트워크
    - 독립/격리된 네트워크 공간
    - default VPC
    - custom VPC : 직접 구성한 VPC

# CIDR
    - VPC 구성 시 IP 주소 범위를 지정해야함.
    - CIDR(classless Inter-Domain Routing)으로 규칙을 지정해 65536개 IP를 지정 가능.

# 서브넷
    - VPC를 작은 네트워크로 나눈 것.
    - example
        - VPC : 10.0.0.0/16
            - public : 10.0.1.0/24
            - private : 10.0.2.0/24
    - AWS 예약된 IP 5개
        - 10.0.1.0 : 네트워크 주소
        - 10.0.1.1 : AWS VPC 라우터 주소
        - 10.0.1.2 : AWS DNS 서버 주소
        - 10.0.1.3 : AWS 미래 사용을 위한 예약용 주소
        - 10.0.1.255 : broadcast 주소
    - 사용 가능한 IP 
        : 256 - 5 : 251개 
# 서브넷 종류
    - public 
        - 외부 인터넷과 직접 통신 가능
        - internet gateway 필요
        - route 경로 필요
        - route table 과 연결 필요
        - 3-tier 기준 web만
        - 인터넷 <-> IGW <-> Routing table <-> public subnet <-> EC2
    - private
        - 외부 인터넷과 통신 불가
        - NAT 게이트웨이를 통해 나가는 통신만 가능
        - 3-tier 기준 was, db
        - 인터넷 <- IGW <- Routing table <- private subnet <- EC2

# 게이트웨이
    - 인터넷과 연결하는 관문
    - IGW
        - IGW
            - VPC와 인터넷 연결 역할
            - public subnet 밑 리소스와 데이터 교환
        - NAT 
            - private subnet 밑 리소스에서 인터넷 데이터 다운로드

# 라우팅 테이블
    - 패킷이 어디로 갈지 결정하는 안내 표지판
    - 패킷이 목적지 IP 로 찾아 갈 수 있게 안내 규칙 집합.
    - public subnet -> `routing table` -> IGW -> 인터넷

# 구조
```
/infra
L version.tf : 공급자에 대한 버전 정의
L provider.tf : 공급자에 대한 정의
L variable.tf : tf 구성 시 사용할 변수 정의
L vpc.tf : vpc 생성 terraform
...
L output.tf
```

# vpc.tf
- 조회
    ```
    data "aws_vpc" "default" {
         # 현재 존재하는 VPC 목록 중에 default vpc 정보를  조회하라.
         default = true
    }
    ```
- 생성
    - 생성이므로 resource를 사용.
    - VPC instance 생성 순서
        - VPC 설정
            - 생성할 resource : vpc only / vpc + else
            - 이름/태그
                - tags = { Name = "..." }
            - IPv4 CIDR 블록
                - cidr_block = "0.0.0.0/0"
            - 가용 영역 수 설정 ( 생략 가능 )
            - public subnet 수 설정 ( 생략 가능 )
            - private subnet 수 설정 ( 생략 가능 )
            - 구성 상 설정 **필수**
                - enable_dns_hostnames = true
                - enable_dns_support = true
        - subnet 설정
            - 이름/태그 설정
            - 의존성 설정 **필수**
            - CIDR 가용영역 설정
            - 가용영역 AZ 지정
        - Gateway 설정
            - internet gateway 생성
                - 이름/ 태그 - 선택사항
                - tag : 태그를 사용해 리소스를 검색 및 필터링 가능.
        - routing table 설정
            - routing table은 igw 와 subnet을 연결한다.

        - public subnet 과 routing table 연결
            - aws_route_table_association 의 resource를 만든다.
            - subnet_id = aws_subnet.public.id
            - route_table_id = aws_route_table.public.id