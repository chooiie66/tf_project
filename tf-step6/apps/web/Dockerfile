FROM nginx:stable-alpine

#설정 파일 카피
COPY nginx.conf /etc/nginx/nginx.conf
COPY index.html /user/share/nginx/html/index.html

# 포트지정
expose 80
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 CMD wget - qO - http://127.0.0.1/health || exit 1