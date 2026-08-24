---
title: "07. 강건 이상치 점수 — 평균·표준편차의 함정"
parent: 예제 모음
nav_order: 7
---

# 07. 강건 이상치 점수 — 평균·표준편차의 함정
{: .no_toc }

**난이도** ★★☆ · **Level 2 · 컬럼 전체를 보는 계산** · 컬럼 함수 (Column function)

이상치를 찾겠다고 표준편차를 쓰면, 정작 그 이상치가 표준편차를 부풀려 자기 자신을 숨깁니다. 중앙값과 MAD 로 바꿉니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/07_mad_score.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `MadScore` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[EQP_ID]` |

```text
MadScore([THICKNESS], [EQP_ID])
```

---

## 시나리오

설비별 계측값에서 튀는 값을 찾습니다.
가장 흔한 방법은 **Z 점수** 입니다. `(값 - 평균) / 표준편차`, 3을 넘으면 이상치.

그런데 이 방법에는 잘 알려진 함정이 있습니다.
**이상치가 평균과 표준편차를 동시에 오염시킨다**는 것입니다.
값 하나가 크게 튀면 표준편차가 같이 커지고, 결국 그 값의 Z 점수는 3을 넘지 못합니다.
**찾으려는 대상이 탐지기를 망가뜨립니다.**

## 왜 표현식으로는 어려운가

Spotfire 표현식으로 Z 점수는 만들 수 있습니다.

```text
([THICKNESS] - Avg([THICKNESS]) OVER ([EQP_ID])) / StdDev([THICKNESS]) OVER ([EQP_ID])
```

문제는 **강건 통계로 바꾸는 순간**입니다. 중앙값까지는 `Median()` 이 있으니 되지만,
**MAD(중앙값 절대편차)** 는 `median(|x - median(x)|)` 이라 **중앙값 계산이 두 번 중첩**됩니다.
집계의 결과를 다시 집계에 넣는 구조라 표현식으로는 자연스럽게 쓰이지 않습니다.

R 에는 `mad()` 가 그냥 있습니다.

## 스크립트

```r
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
```

## 핵심 포인트

- **`mad()` 안의 1.4826 은 마법의 숫자가 아닙니다.**
  정규분포에서 MAD 에 이 값을 곱하면 표준편차와 같아지도록 맞춘 보정 상수입니다.
  덕분에 **점수를 Z 점수와 같은 눈금으로 읽을 수 있습니다.**
  판정 기준은 보통 `|점수| > 3.5` 를 씁니다(Iglewicz–Hoaglin 권고).
- **`spread == 0` 방어가 없으면 0으로 나누게 됩니다.**
  값이 한 곳에 몰린 그룹(설정값이 고정된 레시피 등)에서 실제로 일어납니다.
  결과는 `Inf` 로 채워지고, 그걸로 만든 차트는 축이 무너집니다.
- **표본이 적은 그룹은 계산하지 않습니다.**
  10개짜리 표본의 강건 점수는 숫자는 나오지만 의미가 없습니다.
  `next` 로 건너뛰면 그 그룹은 NA 로 남고, 화면에서 "판정 불가"로 구분됩니다.
  **억지로 숫자를 만드는 것보다 비워 두는 편이 정직합니다.**
- 이 함수는 **계산된 컬럼으로 만들면 필터와 무관하게 전체 행 기준**으로 계산됩니다.
  "지금 화면에 보이는 것만 기준으로" 판정하고 싶다면 계산된 컬럼이 아니라
  시각화 축의 사용자 지정 표현식에서 호출하거나, 데이터 함수 쪽을 검토하세요.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 Real)용 R 스크립트.
input1=측정값(numeric), input2=그룹키(character)

그룹별로 중앙값과 MAD 를 구해 강건 Z 점수 (x - median) / mad 를 output 에 담아줘.
- mad() 는 stats 패키지 기본, na.rm=TRUE
- mad 가 0이거나 NA 인 그룹, 유효 표본 10개 미만인 그룹은 NA 로 남길 것
- 출력 길이 = 입력 길이, 원래 행 순서 유지
- base R 만
```

## 확인 & 응용

- 같은 데이터로 **일반 Z 점수와 강건 점수를 나란히** 만들어 산점도로 비교해 보세요.
  이 데이터에는 **일반 Z 로는 1.4 도 안 되는데 강건 점수로는 7.9 에 달하는 행이 33개** 있습니다.
  평균과 표준편차가 이미 오염되어 자기 자신을 숨긴 것입니다. 그게 이 예제의 요점입니다.
- 응용: 점수 대신 `"OUT"`/`"OK"` 문자열을 반환하는 판정 함수(String).
  차트 색상 지정에 바로 쓸 수 있어 실무에서는 이쪽을 더 많이 씁니다.
- 응용: 시간 창 안에서만 중앙값을 구하는 **Hampel 필터** — [08번](../08-ewma/) 의 이동 계산과 조합합니다.

