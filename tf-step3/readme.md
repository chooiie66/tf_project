# 목표 시스템
- VPC 구성 / 서브넷 구성 / 게이트웨이 구성 등 -> 네트워크에 대한 구성
## 일반 구성
----
```
                  Internet
                      │
              Internet Gateway
                      │
               ┌──────────────┐
               │     VPC      │
               │10.0.0.0/16   │
               └──────────────┘
                 │          │
        ┌────────┘          └────────┐
        │                            │
 Public Subnet                 Private Subnet
10.0.1.0/24                   10.0.2.0/24
        │                            │
      EC2(Web)                   EC2(DB, WAS)
        │                            │
    Public IP                    Private 
```
## 게이트웨이 포함한 패킷 이동
```
+-----------------------------------------------------------------------------------+
| AWS Cloud (ap-northeast-2 : 서울 리전)                                            |
|                                                                                   |
|  [ VPC: 10.0.0.0/16 ] (가상 네트워크 )                                            |
|                                                                                   |
|   +---------------------------------------+ +----------------------------------+  |
|   | Public Subnet (10.0.1.0/24)           | | Private Subnet (10.0.2.0.0/24)   |  |
|   | (외부 공개 구역)                      | | (내부 보안 구역)                 |  |
|   |                                       | |                                  |  |
|   |  [ ALB / Bastion / web ]              | |  [ EKS Worker Node / DB, WAS ]   |  |
|   +---------------------------------------+ +----------------------------------+  |
|                       |                                      |                    |
|                       | (직접 연결)                          | (NAT 통해 출구만 연결) |
|                       v                                      v                    |
|             [ Internet Gateway:IGW/요청/응답 ok ]    [NAT Gateway: 고가/pull 만]  |
|                      |                                       |                    |
+----------------------+---------------------------------------+--------------------+
                       |                                       |
                       +------------------[ 인터넷  ]------------+
```

## 보안 / 방화벽 목표 시스템
```
            [ Internet / External ]
                    │
                    ▼
        ┌──────────────────────────────┐
        │        Subnet Boundary       │
        │   ┌──────────────────────┐   │
        │   │ Network ACL (NACL)   │ ⬅️ 1차 검문 (Stateless, 서브넷 단위)
        │   └──────────┬───────────┘   │
        │              │               │
        │              ▼               │
        │   ┌──────────────────────┐   │
        │   │ Security Group (SG)  │ ⬅️ 2차 검문 (Stateful, 인스턴스/ENI 단위)
        │   └──────────┬───────────┘   │
        │              │               │
        │              ▼               │
        │   ┌──────────────────────┐   │
        │   │     EC2 Instance     │ ⬅️ 최종 도착지
        │   └──────────────────────┘   │
        └──────────────────────────────┘
```

## 목표
- 특정 회사/ 서비스 전용으로 클라우드 내에서 네트워크 구축 -> VPC
- basic branch에서는 vpc default를 사용해서 인프라를 구축 => 전용 VPC 생성해 인프라구축
- VPC/서브넷/라우팅테이블/연결/igw/nat/sg 구성
        - 1개 ec2를 커스텀 vpc 연결해 인프라 구성.
        - n개 ec2를 서브넷(web), 프라이빗 서버(was,db)
        - nat gateway 연결(1회성, 비용), ssh manager(웹 접속)
        - ssh manager(웹 접속)
        - 추후, 이 기반 CI/CD, 쿠버네티스 확장 => 대시보드(그라피나, 프로메테우스)
# 구성
## VPC
- 정의
        - AWS( 클라우드 생테계, 제품)  안에 개인/기업이 직접 만드는 사설 네트워크
        - 독립된(격리된) 네트워크 공간
- 포지션 비유
        - 리전 : 대한민국 
        - VPC : 아파트 단지 (전국적 존재)
        - subnet : 동( 210동, 102동 , ...)
        - ec2 : 각 집(101동 201호, ...) 고유한 주소 가지고 입주
        - Internet gateway : 아파트 정문(외부 통신, 트래픽 입출 가능)
        - router table : 안내 표지판(주소, 길, K-> 리소스로 찾아갈 수 있ㅓ=
        - sercurity group : 각 세대에 집 현관문 ㄴ-> 특정 포트만 들어옴 ( 인바운드, 아웃바은ㄷ, 0)
        - NACL ( network access conrol unit ) : 각 동/단지 출입 통제 ( VPC )
        -----
        - NAT Gateway   
                -  private subnet 위해 구성
                        - S/W 유지 보수, 업데이트 등 위해 pull만 지원, 고가 레이트웨이
- 종류
        - default VPC
        - 커스텀 VPC
                - 직접 구성 ( 스펙에 맞춰 )
## CIDR
- VPC 구성 시 IP 주소 범위 지정
- CIDR(classless inter-domain routing) 규칙 지정 65536개 IP를 지정할 수 있다.
# 구조
```
/infra
L version.tf
L provider.tf
L variable.tf
L vpc.tf


L output.tf
```

# 인프라 구성
```
# 초기화
terraform -chdir=./tf-step3/infra init
# 포맷팅
terraform -chdir=./tf-step3/infra fmt
# 유효성
terraform -chdir=./tf-step3/infra validate

```