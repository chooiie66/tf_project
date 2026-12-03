###########################
# VPC 및 관련 리소스 구성
###########################

# 1. vpc

# 2. subnet
## 2-1. public alb/nat(x) subnet    - alb, nat gateway(x) : readme.md 참고. alb : 로드밸런서
## 2-2. private [application] subnet- web, internal alb, was
## 2-3. private [db/rds] subnet     - rds/web

# 3. public igw 

# 4. public route table

# 5. public route table association

# 6. (X) eip

# 7. (X) nat gateway

# 8. private route table - nat (X), was(O)

# 9. private route table association 

# 10. private route table - rds/db 

# 11. private route table assocation