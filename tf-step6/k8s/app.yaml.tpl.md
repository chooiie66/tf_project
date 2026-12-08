#-----------------------------------------
# Namespace : 리소스 분리(클러스터 내부에서 각각 앱별로 분리)
#--------------------------------------------
apiVersion: v1
kind: Namespace
metadata:
  name: ${APP_NAMESPACE}
---

#-----------------------------------------
# IngressClassParams : ALB 상세 옵션
# EKS ALB의 기본 옵션 설정
#--------------------------------------------
apiVersion: eks.amazonaws.com/v1
kind: IngressClassParams        # 쿠버네티스가 생성할 리소스 유형
metadata:                       # 리소스 이름
  name: alb
spec:
  scheme: internet-facing       # 인터넷에서 접근 가능한 PUBLIC ALB 구성
---
#-----------------------------------------
# IngressClass : 컨트롤러 지정
# Ingress를 AWS ALB와 연결하는 클래스 설정
#--------------------------------------------
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: alb
  annotations:
    ingressclass.kubernetes.io/is-default-class: "true"
spec:
  controller: eks.amazonaws.com/alb
  parameters:                             # Ingress Class 리소스는 IngressClassParam 연결( 리소스 참조 )
    apiGroup: eks.amazonaws.com
    kind: IngressClassParams
    name: alb                             # 참조 대상의 이름 : alb
---

#-----------------------------------------
# Ingress : 외부 요청 전달 규칙, 외부 요청에 대한 라우팅 처리
# 트래픽 흐름:  인터넷 <-> ALB <-> Ingress <-> Web Service <-> Web Pod(container)'s <-> Was Service <-> Was Pod(container)'s <-> Rds
# 외부에서 들어온 요청을 public alb를 통해 web service에게 전달.
#--------------------------------------------
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: public-alb                            # 리소스 최종 이름
  namespace: ${APP_NAMESPACE}                 # 소속되는 이름 공간
spec:
  ingressClassName: alb                       # IngressClassname 지정 => alb
  rules:                                      # 규칙 -> 트레픽의 통과( HTTP, 80 포트)
    - http:                                   # 규칙 : http
        paths:                                
          - path: /                           # url 경로
            pathType: Prefix                  # 기준 경로를 기준으로 하위 경로까지 매칭
            backend:                          # ingress 뒤로 어디로 전달?
              service:                        # service로 전달. 
                name: web-service             # 서비스의 이름 : web-service
                port:                         # 포트 지정
                  number: 80                  # 80 포트
---

# 아래처럼 선언 -> 상태로 관리 -> 쿠버네티스의 컨트롤 플레인은 이 상태를 유지하려고 함 -> 오케스트레이션이 됨. 
#-----------------------------------------
# Web Service : Pod 접근 및 연결
#--------------------------------------------
apiVersion: v1
kind: Service                   # 리소스 종류, pod들의 대변인, 앞단에서 처리
metadata:
  name: web-service             # 리소스 명 정의
  namespace: ${APP_NAMESPACE}   # 소속 네임스페이스(이름공간) 지정
spec:
  selector:                     # 라벨 기준으로 다음 대상 리소스 선택 
    app: web                    # 다음 애플리케이션 식별 라벨 web 지정
  ports:                        # 서비스 포트, 프로토콜 등 목록 지정
    - name: http                # 포트의 논리적인 이름 부여
      port: 80                  # 포트 
      targetPort: http          # 대상 pod의 컨테이너 처리 프로토콜 포트 -> http
  type: ClusterIP               # 사전에 정의된 명칭 : cluster 내부 전용 service 유형
                                # ClusterIP [v]     : 클러스터 내부 전용
                                # NodePort          : 클러스터 외부 접근 가능
                                # LoadBalancer      : 로드밸런서 역할, 외부/내부 네트워크 접근 
                                # ExternalName      : 외부 전용
---

#-----------------------------------------
# Web Deployment : Web Pod 생성/복구/배포
#--------------------------------------------
apiVersion: apps/v1
kind: Deployment                              # 리소스 유형(Pod 생성,복구,배포,...관리)
metadata:   
  name: web                                   # 리소스 명 web, pod 관리              
  namespace: ${APP_NAMESPACE}                 # 리소스가 속할 namespace
spec:
  replicas: 2                                 # deployment가 초기에 구성할 목표 pod 개수
  selector:                                   # 대상들 중에 서칭
    matchLabels:                              # 라벨이 일치해야 함.
      app: web                                # 라벨명은 web 
  template:                                   # pod의 설계도. deployment가 실행할 pod의 설계도. 
    metadata:                                 # pod 메타데이터
      labels:                                 # 라벨
        app: web                              # 어플리케이션 라벨 web 
        tier: frontend                        # 티어 라벨 frontend -> 계층 식별용 
    spec:                                     # pod 스펙 (container, scheduling) 설정
                                              # 가용 영역(AZ) 간에 pod 개수 차이가 절대 1개보다 더 벌어지면 안된다.
                                              # 조건이 맞지 않으면 신규 pod를 아예 만들지도 말아라. 라는 의미.
                                              # A 동과 C 동의 pod 개수에 대한 편차 조절 규칙
      topologySpreadConstraints:              # pod 가용 영역에서 분산에 대한 스케줄링 조건
        - maxSkew: 1                          # 분산 계산을 할 때 편차의 최대 수       ->   1개 이상 벌어지면 안된다. 
          minDomains: 2                       # 분산 계산을 할 때 최소 적격(가용 가능한) pod의 수 (도메인 수)
                                              # 최소 2개 이상 AZ가 살아있고, 스케줄이 가능한 상태일 때 계산 시작
          topologyKey: topology.kubernetes.io/zone # 노드를 AZ를 분산 기준으로 사용함.
          whenUnsatisfiable: DoNotSchedule    # 분산 조건을 만족 못하면 신규 pod로 배치 보류
          labelSelector:
            matchLabels:
              app: web                        # 대상 pod를 찾기 위해 라벨을 이용해 특정
      containers:                             # 컨테이너 구성
        - name: web                           # pod 내부에 생성되는 컨테이너의 이름:web
          image: ${WEB_IMAGE}                 # 컨테이너 생성 => 이미지 필요 => ${주소}
          imagePullPolicy: Always             # 컨테이너가 시작하면 레지스트리(ecr)에서 이미지 참조를 꼭 확인. 절차상의 세팅.
          ports:                              # 컨테이너 내부 nginx 구동 => 특정 protocol + 포트 오픈. 
            - name: http                      # 프로토콜
              containerPort: 80               # 포트
          resources:                          # 컨테이너는 어느 정도 cpu, 메모리를 필요로 하는가 
            requests:                         # 요구한다. 
              cpu: 50m                        # CPU 50mg == 0.05 vCPU (t3.micro -> 1vCPU(1000m)의 약 5%), 1000m or 1=> 100% 
              memory: 64Mi                    # 메모리 64Mi 
            limits:                           # 최대 상한선 -> 컨테이너가 사용 가능한 최대치 
              cpu: 300m                       # CPU 최대 300m == 0.3vCPU
              memory: 256Mi                   # 메모리 최대 256Mi 
          readinessProbe:
            httpGet:  
              path: /health                   # 사전에 규정한 URL 
              port: http
            initialDelaySeconds: 3            # 컨테이너 시작 후 첫 검사할 때까지 대기 시간: 3초
            periodSeconds: 10                 # 검사 간격: 10초 
            timeoutSeconds: 3                 # 응답 제한 시간 3초
            failureThreshold: 3
            
          livenessProbe:                      # 컨테이너가 정상 동작하는지 검사해 실패시 재시작 처리
            httpGet:
              path: /health                   # 사전에 규정한 URL 
              port: http
            initialDelaySeconds: 10           # 컨테이너 시작 후 첫 검사할 때까지 대기 시간 : 10초          
            periodSeconds: 20                 # 검사 간격: 20초
            timeoutSeconds: 3                 # 응답 제한 시간 : 3초
            failureThreshold: 3
---

#-----------------------------------------
# Web PodDisruptionBudget : 자발적 중단 시 가용성 보호
#--------------------------------------------
apiVersion: policy/v1
kind: PodDisruptionBudget                             # 리소스 종류
metadata:
  name: web-pdb                                       # 이름 지정
  namespace: ${APP_NAMESPACE}                         # 네임스페이스 지정 => 소속
spec:
  minAvailable: 1                                     # 문제/이유=>pod 중단시 최소 유지해야하는 개수
  selector:
    matchLabels:
      app: web                                        # 대상 pod의 라벨은 오직 web
---

#-----------------------------------------
# Web HorizentalPodAutoscaler : 부하에 따른 pod 조절
#--------------------------------------------
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web-hpa
  namespace: ${APP_NAMESPACE}
spec:
  scaleTargetRef:                         # 대상 리소스 지정
    apiVersion: apps/v1
    kind: Deployment                      # Deployment 대상
    name: web                             # 이름 : web
  minReplicas: 2                          # 최소 유지 pod 개수
  maxReplicas: 6                          # 최대 유지 pod 개수
  behavior:                               # 동작 저책
    scaleDown:                            # 축소(감소)
      stabilizationWindowSeconds: 300     # 축소 시 복제본의 수를 고려하는 시간(초) 설정
  metrics:                                # 확대/축소 판단 근거 => 평가
    - type: Resource
      resource:
        name: cpu                         # CPU 대상
        target:
          type: Utilization               # 요청 자원량 대비 사용율 기준으로 계산
          averageUtilization: 60          # CPU 요청 대비 전체 대상 pod의 평균 목표 사용율(%)
---

## 이상 Web Service ~ Web Pod

# ─────────────────────────────────────────────
# Was Service : Pod 접근 및 연결
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was Deployment : Was Pod 생성, 복구, 배포,..관리
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was PodDisruptionBudget : 자발적 중단 시 가용성 보호
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was HorizontalPodAutoscaler : 부하에 따른 Pod 수 조절
# ─────────────────────────────────────────────

## 이상 was service ~ was pod