# 시간당 드리프트 — 그룹별 회귀 기울기
#
#   input1 = 값(y)   input2 = 시각(x)
#   output = 시간당 변화량 스칼라

y <- as.numeric(input1)
x <- as.numeric(input2) / 3600      # POSIXct 는 초 단위. 시간 단위로 바꾼다

ok <- !is.na(x) & !is.na(y)
x <- x[ok]; y <- y[ok]

if (length(x) < 10) {
  output <- NA_real_
} else {
  # 최소제곱 기울기를 직접 계산한다. lm() 은 그룹마다 호출되면 비싸다.
  xc <- x - mean(x)
  sxx <- sum(xc * xc)
  output <- if (sxx == 0) NA_real_ else round(sum(xc * (y - mean(y))) / sxx, 6)
}
