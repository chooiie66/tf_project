# 개요
- 테라폼 연습 -> IaC(infrastructure as code 인프라자동화코드) 연습

# 정의
- `terraform 은 HCL(hashicorp configuration language)를 기반으로 인프라코드를 정의하고 관리하는 선언형 IaC 도구 중 하나`
- 선언적 구성 언어

# 구성
- terraform : IaC 도구, 인프라 생성, 변경, 삭제, ... 관리 도구
- HCL : 인프라 구성을 코드로 표현한 언어
- provider : amazon aws , azure, gcp 등 APi를 호출하는 역할. 
- *.tf : HCL 기반 설정을 저장하는 단위 
- *.tfvars : 변수를 외부에서 관리하는 파일.
- *.tfstate : 인프라 생성 후 각종 설정 값, 해시 값 등 저장하는 파일




