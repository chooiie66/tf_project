# Step1 기본 파악
# 구조
```
*.tf : terraform 파일
*.tfvars : terraform의 환경 변수 -> 외부에서 세팅할 수 있는 변수들.
provider.tf : 버전, 공급자정보 기술
variables.tf : 테라폼 변수
main.tf
outputs.tf
```
# 인프라 구성 핵심 절차
- 인프라 코드가 있는 위치로 이동
- 테라폼 초기화 : terraform init
	- 결과물
		- .terraform/~ : 
            - 공급자 플러그인
            - 바이너리
            - 모듈
            - 정보 등
        - .terraform.lock.hcl : 
            - provider 모듈의 지정한 버전
            - 해시값 잠금 관리
            - 
- 문법 검사 : terraform validate
    - 옵션 : 형식 맞추기 : terraform fmt
- 시뮬레이터 돌려보기( 실행 계획 확인 ) : terraform plan
- 테라 폼 적용 : terraform apply
- 테라 폼 삭제 : terraform destroy

# 예약어
- data ~~ : 조회
- resource ~~ : 리소스 생성.
- 양식
    [data | resource] "항목" "이름" {
        ...
    }
# 파일
- provider.tf : 공급자의 정보 기재.
- variables.tf : tf 구성 시 사용할 변수를 정의함.
    - variable "region" { ... }
    - variable "instance_type" { ... }
    - variable "key_name" { ... }
- main.tf(ec2.tf 라고 생각해도 무방) : ec2 구성에 대한 모든 설정 선언
    - ec2 인스턴스 생성 순서
        - VPC 구성/생성
            - 만들지 않고 기존의 있던 것 사용 : data로 조회->참조
        - subnet 구성/생성
            - 만들지 않고 기존의 있던 것 사용 : data로 조회 -> 변수화
        - 보안 그룹 생성
            - 각 보안이 다를 것이므로 생성 : resource 사용 -> 생성
        - ec2 생성을 위한 이미지 선택
            - 이미지 조회 후 선택 : data로 조회 -> 변수화 진행.
        - ec2 생성
            - data로 조회한 변수들 사용, resource 로 만든 자원 사용
            - 모두 모아 설정으로 ec2 생성.
            - 항목
                - 이름(태그)
                - ec2 이미지 : data 조회
                - 키 페어 : variables에 만든 변수 사용
                - 네트워크 설정
                    - vpc : data 조회 변수 사용
                    - subnet : data 조회 변수 사용
                - 보안 그룹 : resource로 생성한 변수들 사용
                - 스토리지(생략)
                - 고급설정(생략)
                - IP 임시적 동적 할당
        - 탄력적 IP 생성
- output.tf : 각종 정보 출력 용도. 인프라 구성 후 결과물 값을 보기 위한 용도
    - vpc
    - subnet
    - ami (amazon machine image)
    - EIP ( elastic ip )
    - ec2 instance id
