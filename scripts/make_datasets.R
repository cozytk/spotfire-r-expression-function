# 실습용 CSV 5종을 생성합니다. 시드를 고정했으므로 누가 돌려도 같은 파일이 나옵니다.
#
#   Rscript scripts/make_datasets.R
#
# 여기서 만드는 데이터는 전부 교육용 가상 데이터입니다. 사내 실제 데이터가 아닙니다.
# 다만 "실무에서 실제로 겪는 지저분함"은 일부러 넣어 두었습니다.
#   - 결측치(NA), 이상치, 0 값, 오타가 섞인 문자열, 숫자가 없는 로그 메시지

set.seed(20260824)

root <- dirname(dirname(normalizePath(sub("^--file=", "",
  grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1]))))
data_dir <- file.path(root, "data")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)

write_csv <- function(df, name) {
  path <- file.path(data_dir, name)
  write.csv(df, path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  cat(sprintf("  %-26s %5d행 %2d열\n", name, nrow(df), ncol(df)))
}

# ---------------------------------------------------------------- 1. 공정 계측
steps <- data.frame(
  STEP   = c("PC", "RMG", "CBCMP", "ETCH", "PHOTO"),
  TARGET = c(520, 310, 980, 145, 88),
  TOL    = c(0.03, 0.03, 0.02, 0.05, 0.05),
  SD     = c(4.2, 2.6, 9.5, 2.1, 1.3),
  stringsAsFactors = FALSE
)

eqps <- sprintf("EQP-%02d", 1:6)
n_per <- 300
rows <- list()

for (i in seq_along(eqps)) {
  eqp <- eqps[i]
  st <- steps[((i - 1) %% nrow(steps)) + 1, ]
  t0 <- as.POSIXct("2026-03-02 06:00:00", tz = "UTC") + (i - 1) * 3600
  tm <- t0 + seq_len(n_per) * 600

  drift <- seq(0, st$SD * ifelse(i %% 3 == 0, 2.4, 0.4), length.out = n_per)
  val <- rnorm(n_per, mean = st$TARGET, sd = st$SD) + drift

  # 이상치 2%, 결측 4%, 0값(센서 미취득) 1%
  out_idx <- sample(n_per, round(n_per * 0.02))
  val[out_idx] <- val[out_idx] + sample(c(-1, 1), length(out_idx), TRUE) * st$SD * 6
  val[sample(n_per, round(n_per * 0.01))] <- 0
  val <- round(val, 3)
  val[sample(n_per, round(n_per * 0.04))] <- NA

  rows[[i]] <- data.frame(
    MEAS_TIME = format(tm, "%Y-%m-%d %H:%M:%S"),
    EQP_ID    = eqp,
    STEP      = st$STEP,
    RECIPE    = paste0(st$STEP, "-R", sample(1:3, n_per, TRUE)),
    LOT_ID    = sprintf("K26A-%s-%04d", sample(c("3F7", "5B2", "8K1"), n_per, TRUE),
                        sample(1:900, n_per, TRUE)),
    THICKNESS = val,
    TARGET    = st$TARGET,
    USL       = round(st$TARGET * (1 + st$TOL), 3),
    LSL       = round(st$TARGET * (1 - st$TOL), 3),
    stringsAsFactors = FALSE
  )
}

fab <- do.call(rbind, rows)
fab <- fab[sample(nrow(fab)), ]                 # 시간순 정렬이 보장되지 않는 상황을 재현
fab <- cbind(MEAS_ID = sprintf("M%06d", seq_len(nrow(fab))), fab)
rownames(fab) <- NULL
write_csv(fab, "fab_measurement.csv")

# ---------------------------------------------------------------- 2. 설비 알람
owners <- c("김태경", "박서연", "이준호", "정민아", "최우식", "한지수")
tmpl <- list(
  list(sev = "CRIT", msg = "챔버 압력 이상: PRESSURE=%.2f mTorr (임계 12.00)", lo = 12.1, hi = 18.9),
  list(sev = "CRIT", msg = "RF 반사파 초과: REFLECT=%.2f %% (임계 3.00)",      lo = 3.1,  hi = 9.4),
  list(sev = "WARN", msg = "냉각수 온도 상승: TEMP=%.1f C (임계 26.0)",        lo = 26.1, hi = 33.8),
  list(sev = "WARN", msg = "가스 유량 편차: FLOW=%.1f sccm (설정 120.0)",      lo = 96.0, hi = 143.0),
  list(sev = "INFO", msg = "레시피 변경 완료. 확인 요망",                       lo = NA,   hi = NA),
  list(sev = "INFO", msg = "정기 점검 알림 — 담당자 확인 필요",                  lo = NA,   hi = NA)
)

n_alarm <- 700
alarm_rows <- list()
tcur <- as.POSIXct("2026-03-02 06:00:00", tz = "UTC")
# STATE 는 RUN/IDLE/DOWN 이 '연속 구간'으로 이어지도록 만든다 (rle 예제용)
state_runs <- sample(c("RUN", "IDLE", "DOWN"), 220, TRUE, prob = c(0.6, 0.25, 0.15))
state_len <- sample(2:6, 220, TRUE)
states <- rep(state_runs, state_len)[1:n_alarm]

for (i in seq_len(n_alarm)) {
  t <- tmpl[[sample(seq_along(tmpl), 1, prob = c(.18, .14, .22, .21, .13, .12))]]
  msg <- if (is.na(t$lo)) t$msg else sprintf(t$msg, runif(1, t$lo, t$hi))
  tcur <- tcur + sample(120:2400, 1)
  alarm_rows[[i]] <- data.frame(
    ALARM_TIME = format(tcur, "%Y-%m-%d %H:%M:%S"),
    EQP_ID     = sample(eqps, 1),
    ALARM_CODE = sprintf("ALM-%04d", sample(1000:4999, 1)),
    SEVERITY   = t$sev,
    STATE      = states[i],
    MESSAGE    = msg,
    OWNER      = sample(owners, 1),
    stringsAsFactors = FALSE
  )
}
alarm <- do.call(rbind, alarm_rows)
write_csv(alarm, "equipment_alarm.csv")

# ---------------------------------------------------------------- 3. LOT 마스터
# PRODUCT_RAW 에는 표기 흔들림과 오타를 일부러 섞었다 (문자열 유사도 매칭 예제용)
canonical <- c("DRAM-D5X", "DRAM-D5", "NAND-V8", "NAND-V9", "LOGIC-N3", "CIS-IMX7")
noisy <- c("DRAM D5X", "dram-d5x", "DRAM_D5X", "DRAMD5X", "NADN-V8", "NAND V8",
           "nand-v9", "LOGIC N3", "LOGlC-N3", "CIS IMX7", "CIS-IMX-7")
n_lot <- 180
start <- as.Date("2026-02-16") + sample(0:40, n_lot, TRUE)
lot <- data.frame(
  LOT_ID     = sprintf("K26A-%s-%04d", sample(c("3F7", "5B2", "8K1"), n_lot, TRUE),
                       sample(1:900, n_lot)),
  PRODUCT_RAW = sample(c(canonical, noisy), n_lot, TRUE,
                       prob = c(rep(0.09, length(canonical)), rep(0.05, length(noisy)))),
  LINE       = sample(c("L1", "L2", "L3"), n_lot, TRUE),
  OWNER      = sample(owners, n_lot, TRUE),
  PRIORITY   = sample(c("HOT", "NORMAL", "LOW"), n_lot, TRUE, prob = c(.15, .7, .15)),
  START_DATE = format(start, "%Y-%m-%d"),
  DUE_DATE   = format(start + sample(3:25, n_lot, TRUE), "%Y-%m-%d"),
  stringsAsFactors = FALSE
)
write_csv(lot, "lot_master.csv")

# ---------------------------------------------------------------- 4. 사이트 좌표
sites <- data.frame(
  SITE      = sprintf("S%02d", 1:24),
  SITE_NAME = c("기흥", "화성", "평택", "온양", "천안", "청주", "이천", "구미",
                "광주", "창원", "울산", "포항", "여수", "서산", "당진", "군산",
                "부산", "인천", "대전", "원주", "충주", "제천", "김해", "양산"),
  stringsAsFactors = FALSE
)
sites$LAT <- round(runif(24, 34.8, 37.6), 5)
sites$LON <- round(runif(24, 126.6, 129.3), 5)
sites$HUB_LAT <- 37.24218    # 기흥 허브
sites$HUB_LON <- 127.07799
sites$LAT[c(5, 17)] <- NA    # 좌표 누락 사이트
write_csv(sites, "site_location.csv")

# ---------------------------------------------------------------- 5. 수주 이력
n_ord <- 600
regions <- c("국내", "북미", "유럽", "중화권", "동남아")
products <- c("DRAM-D5X", "NAND-V8", "LOGIC-N3", "CIS-IMX7")
qty <- pmax(1, round(rlnorm(n_ord, 5.2, 0.9)))
price <- round(runif(n_ord, 8, 46), 2)
sales <- data.frame(
  ORDER_DATE      = format(as.Date("2026-01-05") + sample(0:200, n_ord, TRUE), "%Y-%m-%d"),
  REGION          = sample(regions, n_ord, TRUE, prob = c(.3, .25, .18, .17, .1)),
  PRODUCT         = sample(products, n_ord, TRUE),
  SALES_REP       = sample(owners, n_ord, TRUE),
  QTY             = qty,
  UNIT_PRICE      = price,
  DISCOUNT_RATE   = round(pmin(0.35, pmax(0, rnorm(n_ord, 0.08, 0.05))), 3),
  # 수량이 많을수록 리드타임이 길어지는 약한 상관을 심어 둔다 (상관·회귀 예제용)
  LEAD_TIME_DAYS  = round(pmax(1, 6 + 0.0055 * qty + rnorm(n_ord, 0, 3.2)))
)
sales$UNIT_PRICE[sample(n_ord, 12)] <- NA
write_csv(sales, "sales_orders.csv")

cat("완료 — data/ 에 CSV 5종을 만들었습니다.\n")
