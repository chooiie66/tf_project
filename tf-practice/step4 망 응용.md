# 목표 시스템
외부와 통신이 가능한 VPC를 만드는 것. 
private subnet은 web과 outbound로만 통신하는 구조
web만 public subnet으로서 외부와 통신하는 구조를 만드는 것.
사용할 port 들은 [22,80,443], [22,8000], [22,3306] 이다.

# Resource 구성
    AWS
        L VPC
            L Internet Gateway
                L public Route Table
                    L Public subnet
                        L EC2(web) - SG(22,80,443) - EIP
        L Nat Gateway
            L Private Route table
                L private Subnet
                    L EC2(was) - security group
                    L Ec2(db) - security group

# 인프라 구조
/ 
L infra
    L version.tf        : 이전에 사용한 기록 복붙.
    L provider.tf       : 이전에 사용한 기록 복붙 : 
    L variables.tf      : 이전에 사용한 기록 복붙
    L vpc.tf
    L sg.tf
    L ec2.tf
    L outputs.tf

# VPC.tf
## VPC 생성하기
    resource "aws_vpc" "name" { }
## 1. public , private subnet 중 public subnet 생성하기
## 2. public subnet 만들기
    resource "aws_subnet" "name" { }
    - tags = { Name } : 이름 설정
    - vpc_id = subnet을 생성할 vpc 대입
    - cidr_block : cidr
    - availability zone : 가용지역 확인
    - map_public_ip_on_launch : private와 public을 나누는 핵심 옵션.
        - true : public
        - false : private
## 3. public subnet이 외부와 연결될 Internet gateway 생성
    - resource "aws_internet_gateway" "name" { }
    - tag : 이름 붙이기
    - vpc_id = 연결할 vpc 대입
## 4. internet gateway가 데이터를 보낼 route table 생성
    - resource "aws_route_table" "name" { }
    - tags : 이름 붙이기
    - vpc_id : 연결할 vpc 확인
    - route { } : 라우팅 테이블 만들기
        - cidr_block : 접속을 허용할 IP netmask
        - gateway_id{ }: 어떤 gateway의 route table인지 대입.
            - gateway_id = aws_internet_gateway.name.id
## 5. IGW와 subnet 연결하기
    - resource "aws_route_table_association" "name" { }
    - subnet_id : 연결할 subnet 찾기
        - subnet_id = aws_subnet.name.id
    - Route_table_id : 연결할 route table 찾기
        - route_table_id = aws_route_table.name.id

## private subnet 만들기 
## 1. private subnet 만들기
    - resource "aws_subnet" "name" { }
    - tag : 이름 짓기
    - vpc_id : subnet을 만들 vpc 확인
    - map_public_ip_on_launch : private 이므로 false
## 2. nat gateway 용 EIP 생성
    - domain = "VPC"
    - tag 생성
## 3. Nat gateway 생성
    - resource "aws_nat_gateway" "name" { }
    - NAT 에 사용할 수 있는 IP 할당 : allocation_id = aws_eip.name.id
    - NAT와 연결할 private subnet 연결 : aws_subnet.name.id
    - 명시적인 의존성
        IGW가 선행적으로 먼저 생성 된 후 진행함. 
        시스템 적으로 먼저 생성되어야 함.
        NAT의 pull 행위는 IGW를 통해서 외부 인터넷으로 전달됨.
        IGW가 그래서 먼저 구성되어야 함.
    - depends_on = [ aws_internet_gateway.name ]
## 4. NAT의 Routing table 연결. 
    - resource "aws_route_table" "name" { }
    - tags
    - vpc_id = nat와 연결할 VPC 확인
    - 라우팅 테이블 
        - cidr block
        - gateway_id : route table 넣어줄 gateway 설정
## 5. routing table과 private subnet 연결
    - resource "aws_route_table" "name" { }
    - subnet_id : 연결할 subnet의 id
    - routing_table_id = 연결할 routing table의 id

# private 과 public이 각각 gateway를 나누는 이유는 무엇인가?
	nat 라고는 하지만, 그것은 internget gateway도 갖고있는 기능이 아닌가?
	nat gateway는 private 전용으로 만든 특수한 gateway. outbound의 역할만 갖는다. 보안 이슈등 다양한 이유로 nat를쓴다. 

# SG.tf (security Group)
## 목표 : ec2가 2개 생성되며, sg도 3개씩 구성하는 것이다.
## 1. locals : 반복적인 부분 정의
    - locals { } : 해당 tf 파일 내에서 사용할 지역변수 선언.
         name = { }
            - web 
                - ingress : input 허용
                    - ssh
                        - port
                        - cidr
            - was
                - ingress
                    - ssh
                        - port
                        - cidr
            - db
                - ingress
                    - ssh
                        - port
                        - cidr
## 2. SG (Security Group) 구성 -> locals를 이용한 반복 적용
    - resource "aws_security_group" "name" { }
    - for_each : 반복 데이터 설정
        local.name
    - name_prefix : 이름 붙이기
    - description : 설명
    - vpc_id : SG를 적용할 VPC 지정
    - dynamic "ingrss" 을 활용해서 적용할 포트 범위, 프로토콜, cidr_block을 넣는다.
        - for_each = each.value.ingress
        - content { } = 적용할 내용
            - from_port = ingress.value.port
            - to_port = ingress.value.port
            - cidr_blocks = ingress.value.cidr
    - egress{ } : 아웃바운드. 나가는 패킷에 대한 설정.

## 3. WEB -> WAS 규정(role), port 8000 open, access 규정
    - resource "aws_security_group_role" "name" { }
    - type = "ingress"   : 어떤 종류의 role인지 설정
    - from_port
    - to_port
    - protocol
    - source_security_group_id : 어디에서 
    - target_security_gorup_id : 어디로 가는 규정인지 설정.

## 4. web -> DB 규정 (role) , 포트 3306 오픈, access 규정
    - resource "aws_security_group_role" "name" { }
    - type = "ingress"
    - from_port
    - to_port
    - protocol
    - source_security_group_id = aws_security_group.sg["was"].id
    - target_security_group_id = aws_security_grup.sg["db"].id
        - 이것의 reference 흐름은 sg에서 locals의 for_each를 사용해서
            name 변수 속 key값인 db를 통해 value 값을 가져온 것.

# ec2.tf
## 1. locals 반복 내용 구성
    - locals { key = { key = value } key = { key = value } key = ... }
## 2. EC2 생성을 위한 ami 조회
    - data "aws_ami" "name" { }
        - most_recent = true    : 가장 최근 버전을 쓸 것인가?
        - owners = ["amazon"]   : 소유주
        - filter { }            : 용이한 검색을 위한 필털이
## 3. EC2 instance 생성
    - resource "aws_instance" "name" { }
        - for_each = local.name
        - ami = data.aws_ami.name.id
        - instance_type = var.instance_type
        - subnet_id = each.value.subnet
        - key_name = var.key_name
        - vpc_security_group_ids = [ each.value.sg ]