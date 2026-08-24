# 결측값을 시간 순 선형 보간으로 채우기 (설비 안에서만)
#
#   input1 = 값   input2 = 정렬 기준 시각   input3 = 그룹 키
#   output = 보간된 값. 행 순서는 입력 그대로 유지한다.

val <- as.numeric(input1)
tkey <- as.numeric(input2)          # POSIXct 는 as.numeric 하면 초 단위 숫자가 된다
grp <- as.character(input3)

output <- val                        # 먼저 원본을 복사해 두고

for (g in unique(grp)) {
  idx <- which(grp == g)
  idx <- idx[order(tkey[idx])]       # 그룹 안에서 시간 순으로 재배열
  y <- val[idx]
  x <- tkey[idx]

  ok <- !is.na(y) & !is.na(x)
  if (sum(ok) < 2) next              # 성한 점이 2개 미만이면 손대지 않는다

  # rule = 2 : 양 끝 바깥은 가장 가까운 유효값으로 채운다(LOCF/NOCB)
  output[idx] <- approx(x[ok], y[ok], xout = x, method = "linear", rule = 2)$y
}

output <- round(output, 4)
