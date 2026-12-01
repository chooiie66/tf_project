# Step2 문법 파악
# 구조
```
    /tf-step2
        L infra
            L version.tf
            L provider.tf
            L variables.tf
            L terraform.tfvars
            L dev.tfvars
        L readme.md
```
# 변수
- 재사용되는 값을 변수로 정의해 일괄 관리 가능.
- 여러 tf에 걸쳐서 사용 가능.
- 타입 : string number  bool    list    map object
- 문법
    - 변수 선언
        - variable
            variable "name/이름" {
            - type : 타입 설정
                - type = string
                - type = number
                - type = bool
                - type = list
                - type = map
                - type = object
            #기본값 세팅
            - default
                - default = 100
                - default = false
                - default = ["1","2"]
                - default = "영등포역"
                - default = { A="영등포역" , B = 100}
            - description : 설명
        - 사용자 인터럭션 : 사용자가 type 안에서 자유롭게 입력 가능.
            variable "my_port" {
                    type = number
            }
    }
- CLI 명령어 활용법
        - -var 예약어를 활용해 값을 주입 가능.
        - terraform apply -var="age=99" -var"is_old=true"
    - tfvars : 외부에서 환경변수로 추가한 값.
        - terraform.tfvars 에 변수로 추가
- locals
    - 특정 tf 내에서만 사용하는 '상수'. 기본적으로 해당 tf에 한함.
    - 외부에서 수정 불가
    - 양식
        locals {
            project= "인프라 자동화"
            env="dev"
            name=""
        }
    - 사용
        ${local.[멤버변수]}
# 내장 함수
    내장된 함수들
    output "upper" {
        value = upper(local.name)
    }
# for_each
    - 함수들의 내부 멤버변수들에 각각 접근할 수 있게 하는 표현
    - each 로 접근.
    - example
        - locals { servers = { web was db } }
        - for_each = local.servers
        - name = each.key
        - name = each.value
# dynamic 
    - 중첩 블럭 {} 을 이용해 반복해서 생성함
        - 블럭이 n개 발생함
    - 생성이므로 resource 내부에서 사용됨.
    - 구조 동일, 값민 상이한 상태에서 유용함.
    - example
        - locals { ports= [22,80,443]}
        - dynamic "ingress" { for_each = local.ports
                from_port = ingress.value
                to_port = ingress.value
            }

# depends_on
    - 리소스 생성 전에 지정한 리소스가 먼저 생성되어야 함을 명시하는 속성
    - example
        depends_on = [ aws_security_group.ai-cp2-07-sg ]

# lifecycle
    - 리소스 생명주기 관리 속성

# workspace
    - 작업공간(물리적) 동일, 상태(state)만 구분되는 가상 공간.
    - 동일 인프라 구성 코드에서 상태 값을 기반으로 다르게 구성할 때 유용함
    - 생성
        - terraform workspace new test
    - 확인
        - terraform workspace list

# 파일
- dev.tfvars: 특정 환경(개발,배포,..)의 변수값으로 인프라를 구성한다는 의미
    - 적용
        - terraform apply -var-file="dev.tfvars"
    - 변수 
        - environment = "prod"
        - instance_count = 4
    - 로직
        - environment 변수에 4 대입
        - instance_count 변수에 4 대입