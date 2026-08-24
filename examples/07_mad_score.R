# 중앙값·MAD 기반 강건 이상치 점수 (설비별)
#
#   input1 = 값   input2 = 그룹 키
#   output = 강건 Z 점수. |점수| 가 3.5 를 넘으면 이상치로 본다.

val <- as.numeric(input1)
grp <- as.character(input2)

output <- rep(NA_real_, length(val))

for (g in unique(grp)) {
  idx <- which(grp == g)
  x <- val[idx]
  if (sum(!is.na(x)) < 10) next          # 표본이 적으면 점수를 매기지 않는다

  center <- median(x, na.rm = TRUE)
  spread <- mad(x, na.rm = TRUE)         # median(|x - median|) * 1.4826
  if (is.na(spread) || spread == 0) next # 값이 한 곳에 몰려 있으면 계산 불가

  output[idx] <- (x - center) / spread
}

output <- round(output, 4)
