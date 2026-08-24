# 지수가중이동평균(EWMA) — 최근 값에 더 큰 가중을 준 평활값
#
#   input1 = 값   input2 = 정렬 기준 시각   input3 = 그룹 키
#   output = 평활값. alpha 가 클수록 최근 값을 빠르게 따라간다.

ALPHA <- 0.3

val <- as.numeric(input1)
tkey <- as.numeric(input2)
grp <- as.character(input3)

output <- rep(NA_real_, length(val))

for (g in unique(grp)) {
  idx <- which(grp == g)
  idx <- idx[order(tkey[idx])]
  x <- val[idx]

  s <- rep(NA_real_, length(x))
  prev <- NA_real_
  for (i in seq_along(x)) {
    if (is.na(x[i])) { s[i] <- prev; next }            # 결측이면 직전 평활값을 유지
    prev <- if (is.na(prev)) x[i] else ALPHA * x[i] + (1 - ALPHA) * prev
    s[i] <- prev
  }

  output[idx] <- s
}

output <- round(output, 4)
