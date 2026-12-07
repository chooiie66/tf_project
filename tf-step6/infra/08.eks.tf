#-----------------------------------------
# EKS Auto Mode 클러스터 생성 선언
#-----------------------------------------
resource "aws_eks_cluster" "main" {
    # 구성옵션 ( 자동 관리 옵션, 직접 세팅 x)
    bootstrap_self_managed_addons = false

    #https://ap-northeast-2.console.aws.amazon.com/eks/cluster-create?region=ap-northeast-2 참고
    # eks 클러스터 이름
    name = local.cluster_name
    # 버전 (kubectl 1.37, kubernetes 버전 1.37)
    # 하위버전 기재 -> 이슈 -> 1.37
    version = var.Kubernetes_version
    # 클러스터 iam role
    role_arn = aws_iam_role.eks_cluster.arn

    # EKS 접근 방식 
    access_config {
      # kubectl => rest API => 전송
      authentication_mode = "API"
      # 테라폼으로 클러스터를 생성한 IAM 사용자/[v]Role 에 최초 클러스터 관리자 권한 부여
      bootstrap_cluster_creator_admin_permissions = true
    }

    # EKS Auto Mode Compute 설정
    compute_config {
      
    }
    
    # 쿠버네티스 네트워크 설정
    kubernetes_network_config {
      
    }

    # 쿠버네티스 영구 스토리지 설정
    storage_config {
      
    }

    # EKS가 사용하는 vpc, API, endpoint 설정
    vpc_config {
        # 모든 항목에 접근하는 for 과는 또 다른 방법
        subnet_ids = values(aws_subnet.app)[*].id
        # VPC 내부에서 private eks api endpoint 접속을 허용함
        # pod는 private이다.
        endpoint_private_access = true
        # 로컬 PC에서 public eks api를 이용해 endpoint 접속을 허용 => OK 
        endpoint_public_access = true       #CLI를 이용해 접근
        # kubectl을 통해 api 호출될 때 어떤 CIDR 영역에서 허가할 것인가?
        # 컨셉상 모든 대역 오픈, 실제는 개발자 PC, 사내에서만 접근 가능하도록 제한할 수 있음
        public_access_cidrs = var.cluster_endpoint_public_access_cidrs
    }

    # 컨트롤 플레인 로그
    enabled_cluster_log_types = [
        "api",               # API 요청
        "audit",             # 누가 어떤 작업을 수행했는가 기록
        "authenticator",     # AWS IAM 인증 처리        
        "controllerManager", # Deployment, ReplicaSet 제어 > pod 수치/증감
        "scheduler"          # Pod가 어떤 node에 배치되는가 기록
    ]

    # 태그
    tags = {
        Name = local.cluster_name
    }

    # 의존성
    depends_on = [ 
        #권한 -> role 완성
        aws_iam_role_policy_attachment.eks_cluster,
        #권한 -> role 완성
        aws_iam_role_policy_attachment.eks_automode,
        # pod 배포된 네트워크 구성 완료
        aws_route_table_association.app,
        # 컨트롤 플레인 로그 기록할 세팅 완료
        aws_cloudwatch_log_group.eks

     ]
}