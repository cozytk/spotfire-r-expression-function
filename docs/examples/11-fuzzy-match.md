---
title: "11. 표기 흔들림 정규화 — 문자열 유사도 매칭"
parent: 예제 모음
nav_order: 11
---

# 11. 표기 흔들림 정규화 — 문자열 유사도 매칭
{: .no_toc }

**난이도** ★★★ · **Level 3 · 문자열과 시간** · 컬럼 함수 (Column function)

DRAM D5X / dram-d5x / NADN-V8 이 전부 다른 제품으로 집계되는 문제. 편집 거리로 표준 이름에 붙입니다.

사용 데이터: [`lot_master.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/lot_master.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/11_fuzzy_match.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `CanonProduct` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `String` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[PRODUCT_RAW]` |

```text
CanonProduct([PRODUCT_RAW])
```

---

## 시나리오

같은 제품인데 표기가 제각각입니다.

```text
DRAM-D5X   DRAM D5X   dram-d5x   DRAM_D5X   DRAMD5X
NAND-V8    NADN-V8    NAND V8
```

이대로 집계하면 **제품 6종이 17종으로 보입니다.**
막대 차트는 잘게 쪼개지고, 합계는 맞는데 순위는 전부 틀립니다.

## 왜 표현식으로는 어려운가

두 단계로 나눠 보면 명확합니다.

1. **정규화**(대문자화, 특수문자 제거) — 표현식으로도 됩니다. `Upper`, `RXReplace` 로 가능합니다.
2. **오타 흡수**(`NADN` → `NAND`) — **표현식으로는 안 됩니다.**

2번은 "문자 몇 개를 고치면 같아지는가"라는 **편집 거리** 계산이 필요합니다.
표현식 언어에는 그런 함수가 없고, 오타 목록을 `Case` 문으로 일일이 나열하는 것이
현실적인 유일한 우회책입니다. 그 목록은 새 오타가 생길 때마다 늘어납니다.

R 의 `adist()` 는 편집 거리 행렬을 한 번에 돌려줍니다.

## 스크립트

```r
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
```

## 핵심 포인트

- **`unique()` → 계산 → `match()` 로 되돌리기.**
  이 예제에서 가장 중요한 것은 사실 유사도가 아니라 이 패턴입니다.
  18만 행짜리 컬럼이라도 제품명의 **고유값은 20개**입니다.
  고유값에 대해서만 계산하고 `match()` 로 펼치면 **계산량이 1만분의 1**이 됩니다.
  문자열 처리처럼 원소마다 비용이 드는 계산에서는 이 한 줄이 성패를 가릅니다.
- **임계값(`MAX_RATIO`)이 없으면 안 됩니다.**
  `adist` 는 항상 "가장 가까운 것"을 알려 줍니다. 전혀 관계없는 이름이 들어와도
  뭔가에는 붙습니다. **길이 대비 비율로 자르고, 넘으면 NA 로 남기세요.**
  잘못 붙은 매칭은 안 붙은 것보다 훨씬 위험합니다.
- **거리를 길이로 나눕니다.** 절대 거리 2는 `CIS-IMX7`(7자)에서는 크지만
  `LOGIC-N3-REV2`(11자)에서는 작습니다. 이름 길이가 섞여 있으면 비율이 맞습니다.
- `max.col(-d)` 는 **행마다 최솟값의 열 번호**를 구하는 관용구입니다.
  `apply(d, 1, which.min)` 보다 빠릅니다.
- **매칭 결과는 반드시 사람이 한 번 봐야 합니다.**
  고유값 × 매칭 결과 표를 만들어 눈으로 확인하는 절차를 넣으세요.
  자동 매칭은 검토를 없애는 것이 아니라, 검토할 대상을 20건으로 줄여 주는 것입니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 String)용 R 스크립트.
input1 = 표기가 흔들리는 제품명 character 벡터.
표준 이름 목록은 스크립트 상단 상수로: DRAM-D5X, DRAM-D5, NAND-V8, NAND-V9, LOGIC-N3, CIS-IMX7

- 대문자화하고 영숫자만 남겨 정규화한 뒤 adist 로 가장 가까운 표준 이름에 매칭
- (편집거리 / 표준이름 길이) 가 0.34 를 넘으면 NA
- 성능: unique() 로 고유값만 계산하고 match() 로 원래 행에 되돌릴 것
- NA/빈 문자열은 NA
- 출력 길이 = 입력 길이, base R 만 (stringdist 패키지 쓰지 마)
```

## 확인 & 응용

- **고유값 × 매칭 결과 교차표**를 만들어 전부 눈으로 확인하세요. 20행이면 1분입니다.
- 매칭 안 된(NA) 값의 목록을 따로 뽑아 두세요. 새 제품인지 진짜 오타인지 판단해야 합니다.
- 임계값을 0.2 / 0.34 / 0.5 로 바꿔 가며 오매칭이 언제 생기는지 확인해 보세요.
- 응용: 편집 거리 자체를 반환하는 `MatchDistance`(Real) 함수를 함께 등록하면
  **"매칭은 됐지만 자신 없는 행"** 을 화면에서 바로 걸러낼 수 있습니다.

