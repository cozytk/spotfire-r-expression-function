# 분위수 기준 등급 라벨 (설비별 사분위)
#
#   input1 = 값   input2 = 그룹 키
#   output = "A"/"B"/"C"/"D" 문자열. 표본이 부족한 그룹은 NA.

val <- as.numeric(input1)
grp <- as.character(input2)

output <- rep(NA_character_, length(val))

for (g in unique(grp)) {
  idx <- which(grp == g)
  x <- val[idx]
  if (sum(!is.na(x)) < 8) next

  br <- unique(quantile(x, probs = c(0, .25, .5, .75, 1), na.rm = TRUE, type = 7))
  if (length(br) < 3) next               # 값이 몰려 경계가 겹치면 등급을 나눌 수 없다

  labs <- c("D", "C", "B", "A")[seq_len(length(br) - 1)]
  cuts <- cut(x, breaks = br, labels = labs, include.lowest = TRUE)

  output[idx] <- as.character(cuts)      # factor 를 그대로 두지 않는다
}
