# 두 날짜 사이의 영업일 수 (주말·휴일 제외, 시작일과 종료일 모두 포함)
#
#   input1 = 시작일   input2 = 종료일
#   output = 영업일 수(Integer). 종료일이 시작일보다 앞서면 NA.

# 사내 캘린더로 교체해서 쓰세요. 아래는 예시 목록입니다.
HOLIDAYS <- as.Date(c(
  "2026-01-01", "2026-02-16", "2026-02-17", "2026-02-18",
  "2026-03-01", "2026-03-02", "2026-05-05", "2026-05-24", "2026-05-25",
  "2026-06-06", "2026-08-15", "2026-09-24", "2026-09-25", "2026-09-26",
  "2026-10-03", "2026-10-09", "2026-12-25"
))

# tz = "UTC" 를 빼면 안 된다. Spotfire 는 날짜를 UTC 기준 POSIXct 로 넘겨주므로
# 로컬 시간대로 변환하면 한국(UTC+9)에서는 하루가 통째로 밀린다.
d1 <- as.Date(input1, tz = "UTC")
d2 <- as.Date(input2, tz = "UTC")

output <- rep(NA_integer_, length(d1))
ok <- !is.na(d1) & !is.na(d2) & d2 >= d1

if (any(ok)) {
  # 달력을 한 번만 만들고 누적합으로 조회한다. 행마다 날짜를 세지 않는다.
  cal <- seq(min(d1[ok]), max(d2[ok]), by = "day")
  workday <- !(format(cal, "%u") %in% c("6", "7")) & !(cal %in% HOLIDAYS)
  cum <- cumsum(workday)

  i1 <- match(d1[ok], cal)
  i2 <- match(d2[ok], cal)
  output[ok] <- as.integer(cum[i2] - cum[i1] + workday[i1])
}
