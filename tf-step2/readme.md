# 목표
- 테라폼 작성 시 사용하는 주요 문법

# 구조
```
/tf-step2
L infra
    L version.tf                        : 테라폼 구성 시 사용되는 s/w의 버전, **필수**
    L provider.tf                       : aws 공급자에 대한 정보 기술, ** 필수**
L readme.md                             : 설명파일
```

# 실행 (인프라 구성 절차)
- 현재 위치 + 인프라 구성 파일의 경로에 따라 (-chdir) 옵션을 사용할 수 있음.
- 초기화
```
#powershell 방식
terraform "-chdir=./tf-step2/infra" init
#terraform -chdir=./tf-step2/infra init 
terraform -chdir="C:\Users\김석진\Desktop\AI_data_engineer_workspace\tf_project\tf-step2\infra" init

# cmd
terraform -chdir=./tf-step2/infra init
```

# 구조2
```
/tf-step2
L infra
    L version.tf                        : 테라폼 구성 시 사용되는 s/w의 버전, **필수**
    L provider.tf                       : aws 공급자에 대한 정보 기술, ** 필수**
    L variable.tf                       : 변수 제외
    L terraform.tfvars, dev.tfvars      : 변수 정의
L readme.md                             : 설명파일
```

# 변수(variable)
- 타입 -> 값의 형태로 결정
    ```
    string, number, bool, list, map, object
    ```
- 의미 : 
    - 재사용되는 값을 변수로 정의하여 일괄관리 활용.
        -> 여러 tf 파일에 걸쳐서 사용이 가능.
        - variable.tf 기본 작성
        - 실행
        ```
        # 최초 1회
        terraform -chdir=./tf-step2/infra init
        # 포맷 맞추기
        terraform -chdir=./tf-step2/infra fmt
        # 유효성 검사
        terraform -chdir=./tf-step2/infra validate
        # 플랜
        terraform -chdir=./tf-step2/infra plan
        # 적용
        terraform -chdir=./tf-step2/infra apply
        Outputs:
        age = 100
        books = [
            "1",
           "2",
        ]
        is_old = false
        name = "테라폼" 
            stations = {
            "A" = "영등포역"
            "B" = 100
        }    
        ```
    - 외부에서 받아오는 값(*.tfvars), 입력값 대응(-var 옵션)
        - CLI 적용 시 변수값 전달 가능 : "-var" 적용
            ```
            terraform -chdir=./tf-step2/infra apply -var="age=99" -var="is_old=true" 
            ---
            age = "99"      <- 전달 값으로 변경됨
            ...
            is_old = "true" <-- 전달값으로 변경됨
            ...
            ```
        - tfvars : 외부에서 환경변수로 설정한 값 ( 기본값 )
            - terraform.tfvars 변수 추가
            ```
            # 기본값으로 읽어서 변수로 설정
            environment="dev"
            instance_count=1
            age = 50
            ```
        - 실행
            ```
            terraform -chdir=./tf-step2/infra apply
            ```

        - dev.tfvars 내용 기술  
            - variable.tf에 environment, instance_count 변수 선언
            - dev.tfvars 내용 기술.
            ```
            environment = "prod"
            instance_count = 4
            ```
        - 적용
            ```
            # dev.tfvars : 특정 환경(개발, 배포, ...)의 변수값으로 인프라를 구성하시오 라는 의미.
            terraform -chdir=./tf-step2/infra apply -var-file="dev.tfvars"
            ---
            ...
            environment = "prod" <- 지정한 tfvars의 값이 반영되었음.
            instance_count = 4 <- 지정한 tfvars의 값이 반영되었음.
            ...
            ```
        - tf 파일에서 중복되는 변수가 있따면 tf에서 커스텀.
    - 적용 시 입력 ( 사용자 인터렉션 )
        - 변수 선언하되, 기본값 부여 X
        ```
        terraform -chdir=./tf-step2/infra apply
        ---
        var.my_port
        입력 테스트용 포트 <- 실행할 때마다 다른 값을 반영할 수 있음

        Enter a value : 8080
        ...
        ```

# locals
- 특정 tf 내부에서만 사용하는 `상수`, 계산값 등 정의, 외부에서 수정 X
- 태그 명, 이름 조합, 계산 결과 등 유용하게 활용
- 작성 및 실행
```
# -auto-approve: yes 생략 ( 무조건 동의 ) -> 위험함
terraform -chdir=./tf-step2/infra/ apply -auto-approve
...
local_value = "인프라자동화-dev-dev"        <- 동적 구성
...
```

# 구조3
```
/tf-step2
L infra
    L ...
    L locals.tf : 단독 관리 혹은, 필요한 tf 내부에서 정의 가능함.
L ...
```

# function == 함수
- 내장 함수
    ```
        https://developer.hashicorp.com/terraform/language/functions
    ```
            - 특별한 기능 지원을 위해 내장하여 제공함.
- 테스트
```
terraform -chdir=./tf-step2/infra plan    
---
Changes to Outputs:
  + upper          = "인프라 자동화-DEV-DEV"      <- 대문자 처리됨
```
```
terraform -chdir=./tf-step2/infra plan
changes to outputs:
    upper, = "인프라 자동화 dev-dev", "대문자 처리됌
```

# 구조4
```
/tf-step2
L infra
    L ...
    L function.tf : 내장 함수 사용 예시
    L 예시
L ...
```
# for_each ( 반복)
- for 문처럼 반복 형태로 리소스 생성 시 유용
    - 전체 구성 유사, 특정 부분만 상이할 때 유용
        - ec2를 3개 생성하는데, 인스턴스 유형/ 서브넷 유형만 상이함.
- 적용 예시 로그
```
  # terraform_data.server["db"] will be created
  + resource "terraform_data" "server" {
      + id     = (known after apply)
      + input  = {
          + name = "db"
        }
      + output = (known after apply)
    }

  # terraform_data.server["was"] will be created
  + resource "terraform_data" "server" {
      + id     = (known after apply)
      + input  = {
          + name = "was"
        }
      + output = (known after apply)
    }

  # terraform_data.server["web"] will be created
  + resource "terraform_data" "server" {
      + id     = (known after apply)
      + input  = {
          + name = "web"
        }
      + output = (known after apply)
    }
```
        
# 구조5
```
/tf-step2
L infra
    L ...
    L for_each.tf : 내장 함수 사용 예시
    L 예시
L ...
```
# count ( 반복의 수 )
- 같은 내용으로 n개 생성 > 기존 tf 활용
- main.tf
    - ^\s*#.*\r?\n? : 주석 제거 정규식
        - ^ : 시작 문자
        - \s : 화이트 스페이스 ( 공백으로 보이는 모든 문자 대변)
        - * : 0~ 무한대 반복
        - '#' : 타겟
        - . : 모든 문자
        - \r?\n? : 줄바꿈 기호가 0번 혹은 1번 등장

    - fmt 처리
    ```
        terraform -chdir=./tf-step2/count fmt
        terraform -chdir=./tf-step2/count init
        terraform -chdir=./tf-step2/count validate
        ----
        main.tf 에 count 반영
        ----
        terraform -chdir=./tf-step2/count plan
        terraform -chdir=./tf-step2/count apply
        ---
        aws ec2 대시보드 확인 -> 동일한 이름으로 인스턴스 생성되었음
            => 인스턴스간 구분 X => ㅎ결 :
                tags = {
                    Name = "ai-cp2-07-ec2-${count.index+1}"
                }
         => 해결(x) : 인스턴스간 구분 x => 해결 : 공용 접두사 + 해시값
        ---
        terraform -chdir=./tf-step2/count destroy
    ```
# 구조6
```
/tf-step2
    L count
        L basic/*.tf 모두 카피 배치
L ...
```
# dynamic ( 반복 )
- 중첩 블럭({}) 을 반복해 생성
    - 블럭이 n개 발생
- resource 내부에서 사용
    - 보안 그룹 생성 시 ingress는 반복적으로 발생
    - 구조 동일, 값만 상이한 형태 시에 유용
    - ~/count/main.tf 에서 보안그룹에 적용함.
- 확인
```
terraform -chdir=./tf-step2/count plan
```

# depends_on 
- 현재 리소스 생선 전에 지정한 리소스가 먼저 생성되어야 한다. 명시적으로 알려주는 속성
        <-> 암묵적 선언 ( 테라폼 자체 검토) -> 자연스럽게 구성
- 예시
    - main.tf 확인

# lifecycle
- 리소스의 생명 주기를 어떻게 관리할 것인가, 인자
- 주요 유형
    - prevent_destroy : 삭제하지 않겠다.
        - 삭제하지 않을 것들
        - eip : 고정 IP
        - rds : DB, 생성/삭제 오래 걸림, 데이터를 보관하고있음. 
        - S3 bucket : 객체 저장소, 데이터를 보관. 
        - Route53 : 도메인
        - 기타, 프로젝트 상 영속 저장 처리 필요한 것들.
        - 예시
        ```
        resource "aws_eip" "ai-cp2-07-eip" {
            instance = aws_instance.ai-cp2-07-ec2.id
            domain = "vpc"
            # EIP 삭제하지 않는다.--------
            lifecycle {
            prevent_destroy = true
            }
            #-----------------------------
        }
        ```
    - create_before_destroy : 생성 후 삭제한다. 삭제 전에 생성한다. (리소스 교체, 무중단 고려)
        - 약간의 렉은 존재함(서비스 중단)
        - 예시
        ```
        resource "aws_eip" "ai-cp2-07-eip" {
            instance = aws_instance.ai-cp2-07-ec2.id
            domain = "vpc"
        # EIP 삭제하지 않는다.--------
            lifecycle {
            create_before_destroy = true
            }
        #-----------------------------
        }
        ```

# workspace (작업 공간)
- 작업 공간 관리
```

# 목록 조회
terraform -chdir=./tf-step2/count workspace list
---
* default : 기본으로 만들어지는 workspace

# 없는 작업 공간을 선택 => dev 선택
terraform -chdir=./tf-step2/infra workspace select dev
---
Workspace "dev" doesn't exist
you can create this workspace with the "new" subcommand
or include the "-or-create" flag with the "select" subcommand
---
#생성 ( 기본, 개발, 테스트, 운영, ... 상태 지정 )
terraform -chdir=./tf-step2/infra workspace new dev

# 목록 확인
terraform -chdir=./tf-step2/infra workspace list
－－－－
    default
    dev

# 추가 작업공간 생성
terraform -chdir=./tf-step2/count workspace new test
terraform -chdir=./tf-step2/count workspace new prod
terraform -chdir=./tf-step2/count workspace list
```

- 작업공간 (물리적)은 동일, 상태(state)만 구분됨
- 동일 인프라 구성 코드에서 상태(state) 값을 기반으로 다르게 구성할 때 유용.
    - 완전 다른 코드로 구성하길 원하면 => 물리적으로 구분
    - 동일 코드에서 상태에 따라 인스턴스 유형을 다르게 구성
    ```
    # main.tf, 맨 밑에 추가
    ```
-  실습
    ```
    # 워크스페이스 dev로 변경 -> state 가 dev가 됨
    terraform -chdir=./tf-step2/count workspace select dev

    # plan을 통해 생성될 리소스 instance_type 확인 => t3.micro
    terraform -chdir=./tf-step2/count plan
    ---
    # aws_instance.web will be created
    + resource "aws_instance" "web"{
        ...
        + instance_type     = "t3.micro"    <- dev의 인스턴스 타입
        ...
        + tags      = { 
            + "Name" = "web-dev"
        }
        ...
    }
    # 워크스페이스 변경 후 진행
    terraform -chdir=./tf-step2/count workspace select test
    terraform -chdir=./tf-step2/count plan
    ---
    + instance_type = "t3.small"        <- 스펙 변경
    ...
    + tags          = {
        + "Name" = "web-test"           <- test로 변경
    }

    ```
- 워크스페이스 생성
    - 테라폼 코드 1유형
    - state는 환경별로 분리
    - ec2(리소스)는 환경별로 분리
    - 리소스 삭제는 환경별로 삭제
```
/
L terraform.tfstate.d
    L dev
        L terraform.tfstate : apply 후 생성
    L prod
        L terraform.tfstate : apply 후 생성
    L test
        L terraform.tfstate : apply 후 생성
``` 
# state ( 리소스 상태 조회 )
- apply 이후 생성된 인프라 정보에 대한 조회
```
terraform -chdir=./basic state list
---
No state file was found!

State management commands require a state file. Run this command
in a directory where Terraform has been run or use the -state flag
to point the command to a specific state location.
----
```