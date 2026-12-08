#!/usr/bin/env bash
# (Shebang) 선언 -------------
# 권한 조정(1회성) : chmod +x apply-all.sh
# 스크립트 실행    : ./apply-all.sh

#############################################
# 0. 기본 환경 구성 
#############################################
# -e : 명령이 실패하면 즉시 스크립트를 종료
# -E : 함수나 서브셸에서도 ERR 트랩을 상속 (향후 오류 처리 함수 추가시 대용)
# -u : 정의되지 않은 변수를 사용하면 오류로 처리
# -o pipefail : 파이프라인 중간의 명령이 실패해도 전체 명령을 실패로 처리
set -Eeuo pipefail

# 현재 스크립트(appy-all.sh)가 위치한 디렉터리의 절대경로 획득 (앞 명령 성공시만 뒤 명령 수행)
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Terraform 코드가 들어 있는 디렉터리를 지정
INFRA_DIR="${ROOT_DIR}/infra"
# Kubernetes Namespace 이름을 결정 : ${변수:-기본값}
APP_NAMESPACE="${APP_NAMESPACE:-ai-cp2-07}"
# Docker 이미지 태그를 결정
# WEB_REPO:v3-auto, WAS_REPO:v3-auto 등 구성
# Git commit SHA나 빌드 번호를 태그로 사용하는 경우도 다수 존재 -> 해시값
IMAGE_TAG="${IMAGE_TAG:-k8s-auto}"

# 필수 프로그램 검사
# 명령어 배열 정의
required_commands=(terraform aws kubectl docker python3)
# 배열에 있는 명령을 하나씩 반복
for command_name in "${required_commands[@]}"; do
  # 현재 명령이 설치되어 있는지 검사
  # command -v : 명령의 실행 경로를 찾음
  # ! -> 아래 조건을 부정하여 실패함을 잡아서 에러 처리
  # >/dev/null 2>&1 : 표준 출력과 표준 오류를 모두 버림
  if ! command -v "${command_name}" >/dev/null 2>&1; then
    # >&2 : 메시지를 표준출력이 아니라 표준오류 stderr로 보냅
    echo "[ERROR] 필수 명령을 찾을 수 없습니다: ${command_name}" >&2
    # 스크립트를 실패 상태로 종료
    exit 1
  fi # if 종료
done # for 반복문 종료

# AWS 인증 검사
if ! aws sts get-caller-identity >/dev/null 2>&1; then
  echo "[ERROR] AWS CLI 인증이 필요합니다. aws configure 또는 AWS_PROFILE을 확인하세요." >&2
  exit 1
fi

# Docker daemon 검사
if ! docker info >/dev/null 2>&1; then
  echo "[ERROR] Docker daemon이 실행 중이 아닙니다." >&2
  exit 1
fi

# Terraform 변수 파일 검사
if [[ ! -f "${INFRA_DIR}/terraform.tfvars" ]]; then
  echo "[ERROR] ${INFRA_DIR}/terraform.tfvars 파일이 없습니다." >&2
  echo "cp 01-infra/terraform.tfvars.example 01-infra/terraform.tfvars 후 다시 실행하세요." >&2
  exit 1
fi
