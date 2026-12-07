# 목표 시스템
## v1 : 컨테이너 없이 만들기
terraform -> production aws -> 3-tier -> multi-az -> ALB -> ASG -> RDS

## v2 : 컨테이너 위주로 만들어보기

## v3 : 개발 코드 얹어서 만들어보기

## v4 : 미래

# infrastructure engineering
 - 운영 가능한 인프라 구축
 - 특징
    - 고가용성
        - ALB(Auto Load Balancer)가 web에 장애 발생/높은 부하 -> web2로 트래픽 우회.
    - 확장성
        - 접속 증가/감소 -> 직접 ec2 개수 증감 -> 자동 관리 목표
        - Auto scaling group 
    - 불변 인프라
        - ec2 구성 => launch template 구성 -> 신규 생성 시 자동 설치 -> 자동화 
        - 내용 변경 감지 -> launch template 반응 -> EC2 순차적 교체 -> 무중단 구성 -> 쿠버네틱스 컨테이너 교체
    - 로드 밸런싱
        - 고 가용성 목표 달성
        - 구성 
            client -> web 이었던 구성을
            client -> auto load balancer(EIP 연결) -> web1 or web2
            로 만드는 것이 1차 목표.

# 구성도
- internet
- IGW
- public ALB (EIP, 도메인, 퍼블릭 서브넷)
- Web Auto Scaling Group (ASG, 최소 2개 구성, 확장성 조건 명시, 최대 n개)
    L WEB EC2 AZ:a              L WEB EC2 AZ:C
- Internal ALB  ( 프라이빗 서브넷, web <-> was, 로드 밸런싱)
- Was auto scaling group
    L WEB EC2 AZ:a              L WEB EC2 AZ:C
- RDS MySQL Multi-AZ(고 가용성, db 용량이 부족-> 자동증가 설정 -> AWS RDS 자동 처리 -> 활성화 하면 적용)
    L Primary
    L Standby

# 인프라 코드
/tf-step5
L infra
    L version.tf
    L provider.tf
    L variables.tf
    L locals.tf
    L vpc.tf
    L sg.tf
    L alb.tf
    L asg.tf
    L launch_templates.tf
    L data.tf
    L iam.tf
    L userdata-web.sh.tftpl
    L userdata-was.sh.tftpl
    L outputs.tf

# variables.tf
    - 추가된 항목
        - variable "web_desired_capacity"
        - variable "was_desired_capacity"
# locals.tf
    - local.project
    - local.comman_tags : project / environment / manageby
    - local.azs : availableZone
    - local.public_subnets  : a / c
    - local.app_subnets     : a / c
    - local.db_subnets      : a / c

# vpc.tf
    - 1. vpc 생성
    - 2. subnet 생성
        - 2.1 public     : map_public_ip_on_launch = true
        - 2.2 private was: map_public_ip_on_launch = false
        - 2.3 private db : map_public_ip_on_launch = false
    - 3. public igw 생성
        resource "aws_internet_gateway" "name" { }
            - tag : name
            - vpc_id = aws_vpc.name.id
    - 4. public route table 생성
        - resource "aws_route_table" "name" { }
            - tags : Name
            - vpc_id
            - route { cidr_block, gateway_id }
    - 5. route table association
        - for_each = aws_subnet.public
        - subnet_id = each.value.id
        - route_table_id = aws_route_table.name.id