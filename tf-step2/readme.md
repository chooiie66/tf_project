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
#ps 방식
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
        ```
    - 외부에서 받아오는 값(*.tfvars), 입력값 대응(-var 옵션)
        - tfvars : 외부에서 환경변수로 설정한 값 ( 기본값 )
        - tf 파일에서 중복되는 변수가 있따면 tf에서 커스텀.