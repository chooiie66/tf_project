#############################################
# PEM을 사용 X, SSM Session Manager를 사용하도록 IAM Role 정의 -> 프로필 구성
# subnet 유형에 상관없이 접속 가능하도록 구성
# IAM
# 최대 보안, IAM 인증
# IAM 기반 인증을 사용함. SSH 키, 베스천 호스트 또는 인바운트 포트를 사용하지 않고도 연결할 수 있음.
#############################################

# 1. 정책 조회 -> data
# ec2의 정책 
data "aws_iam_policy_document" "ec2_assume" {
    statement{
        actions = ["sts:AssumeRole"]
        # ec2 조회
        principals {
            type = "Service"
            identifiers = ["ec2.amazon.com"] # s3.amazon.com => 서비스명.amazon.com 
        }
    }
}
# 2. role 생성
resource "aws_iam_role" "ec2_role"{
    # 역할명 (고유해야함 -> 본인 번호 개입)
    name = "${local.project}-ec2-ssm-role"
    # json 형태로 제공 
    assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

# 3. role(역할) 에 정책을 연결 -> ssm 기능 추가 
resource "aws_iam_role_policy_attachment" "ssm"{
    role        = aws_iam_role.ec2_role.name # 이름도 고유함
    policy_arn  = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
# 4. 프로필 요구 시 프로필 구성