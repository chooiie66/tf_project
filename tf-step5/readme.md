# 목표 시스템
## 목표는 이것들을 만들어 보면서 불편함을 못느끼는 익숙함을 갖는 것.
## v1 - 컨테이너 없이 만들기
- infrastructure engineering : 운영 가능한 인프라 구축
```
terraform -> production aws -> 3-tier -> multi az(availability zone) 멀티존 -> ALB(load balancer 어플리케이션 로드밸런서) -> ASG( auto scaling group ) -> RDS

# 접속
SSM System Manager 적용 -> ec2 접속 -> pem 배제 (보안 강화)
```
## v2 컨테이너 위주로 만들어보기
- platform engineering : 컨테이너 플랫폼 구축 -> 쿠버네틱스 기반으로 전체 재구성
```
terraform -> EKS -> `container` -> deployment -> service -> ingress
```
## v3 개발 코드 얹어서 만들어보기
- devops : CI/CD 
- GitOps 구성
```
Github -> Github Action : CI 담당 / ArgoCD : CD 담당 -> ECR/EKS 관여
```
## v4 
- Obserability : 운영 및 모니터링
```
프로메테우스, 그라파나 => 매트릭 구성 => 알림(슬랙 연결 등) => 관제 
```