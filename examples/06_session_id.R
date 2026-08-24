# 상태가 바뀔 때마다 1씩 증가하는 연속 구간 번호
#
#   input1 = 상태 컬럼   input2 = 정렬 기준 시각   input3 = 그룹 키
#   output = 구간 번호(Integer). 그룹이 달라도 번호가 겹치지 않는다.

state <- as.character(input1)
tkey <- as.numeric(input2)
grp <- as.character(input3)

output <- rep(NA_integer_, length(state))
offset <- 0L

for (g in unique(grp)) {
  idx <- which(grp == g)
  idx <- idx[order(tkey[idx])]
  s <- state[idx]

  # 앞 행과 값이 달라지는 지점이 새 구간의 시작이다
  changed <- c(TRUE, s[-1] != s[-length(s)])
  changed[is.na(changed)] <- TRUE            # 결측은 새 구간으로 본다

  output[idx] <- offset + cumsum(changed)
  offset <- offset + sum(changed)
}

output <- as.integer(output)
