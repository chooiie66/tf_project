# 목표
- v1 버전을 기반으로 쿠버네틱스 도입 -> 리팩토리 진행(구조 전면 조정)
- 쿠버네티스
    - 구성
        - 디테일하게 직접 전체를 구성
            - 온프레미스, 클라우드 내 커스텀 구성
        - auto mode(관리파트)를 기반 + 데이터 파트 직접 구성
            - EKS, ECR를 활용 + IaC 적용 구성
# 쿠버네틱스
- 컨테이너를 여러 서버에 배치, 장애 발생시 복구, 트래픽에 따라 컨테이너 확장/감소하는 시스템
- 수많은 컨테이너화된 애플리케이션의 배포,확장,관리를 자동화하는 오픈소스 기반의 컨테이너 `오케스트레이션 표준 플랫폼`
- 클러스터 단위로 작동
    - aws eks에서 쿠버네티스 1개 생성 > 클러스터 1개 생성
        - 구성
            - 컨트롤 플레인 (마스터 노드) > 전체 클러스터의 두뇌 역할 > auto mode 사용 시 자동 구성
            - 데이터 플레인 (워커   노드) > 실제 컨테이너 애플리케이션 구동/실제 일을 하는 역할 > auto mode 사용 시
                집중적 커스텀 영역
# 쿠버네티스 구조
- 쿠버네티스 중심 기반 구성
![쿠버네티스 중심 기반 구성](./쿠버네티스구조_2.png)

- AWS EKS 중심 기반 구성
![AWS EKS 중심 기반 구성](./쿠버네티스구조_1.png)

# 트래픽 흐름도
```
                         Internet
                            │
                            ▼
                 AWS Application Load Balancer
                            │
                      Kubernetes Ingress
                            │
                            ▼
                    WEB Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WEB Pod 1                 WEB Pod 2
        Nginx Container           Nginx Container
                │
                └───────────┬───────────┘
                            │
                            ▼
                    WAS Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WAS Pod 1                 WAS Pod 2
        FastAPI Container         FastAPI Container
                │                       │
                └───────────┬───────────┘
                            │
                            ▼
                     Amazon RDS MySQL
                      Multi-AZ 구성
```