# 표기가 흔들리는 제품명을 표준 이름으로 맞추기 (편집 거리)
#
#   input1 = 원본 제품명(String)
#   output = 매칭된 표준 이름. 너무 멀면 NA.

CANON <- c("DRAM-D5X", "DRAM-D5", "NAND-V8", "NAND-V9", "LOGIC-N3", "CIS-IMX7")
MAX_RATIO <- 0.34            # 표준 이름 길이 대비 편집 거리 허용치

strip <- function(x) gsub("[^A-Z0-9]", "", toupper(x))   # 공백/하이픈/언더스코어 제거

raw <- as.character(input1)
norm <- strip(raw)
canon_norm <- strip(CANON)

# 값의 종류만 계산한다. 18만 행이어도 실제 비교는 고유값 개수만큼만 일어난다.
uniq <- unique(norm)
safe <- ifelse(is.na(uniq), "", uniq)

d <- adist(safe, canon_norm)                       # 고유값 × 표준이름 편집거리 행렬
best <- max.col(-d, ties.method = "first")         # 행마다 거리가 가장 작은 열
ratio <- d[cbind(seq_along(safe), best)] / nchar(canon_norm[best])

mapped <- CANON[best]
mapped[is.na(uniq) | !nzchar(safe) | ratio > MAX_RATIO] <- NA_character_

output <- mapped[match(norm, uniq)]                # 원래 행 순서로 되돌린다
