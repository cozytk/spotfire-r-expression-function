---
title: "08. EWMA 평활 — 앞 결과가 다음 입력이 되는 계산"
parent: 예제 모음
nav_order: 8
---

# 08. EWMA 평활 — 앞 결과가 다음 입력이 되는 계산
{: .no_toc }

**난이도** ★★★ · **Level 2 · 컬럼 전체를 보는 계산** · 컬럼 함수 (Column function)

이동평균은 Spotfire OVER 로도 됩니다. EWMA 는 안 됩니다. 그 차이가 어디서 오는지가 이 예제의 주제입니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/08_ewma.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `Ewma` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[MEAS_TIME]` |
| `input3` | `[EQP_ID]` |

```text
Ewma([THICKNESS], [MEAS_TIME], [EQP_ID])
```

---

## 시나리오

계측값에 노이즈가 많아 추세가 보이지 않습니다. 평활이 필요합니다.
`EWMA_t = α·x_t + (1-α)·EWMA_(t-1)` — 최근 값에 큰 가중을 주면서 과거를 지수적으로 잊습니다.

SPC 의 EWMA 관리도, 설비 드리프트 감시, 수요 예측의 지수평활이 전부 이 식입니다.

## 왜 표현식으로는 어려운가

먼저 **되는 것**부터 짚고 가야 합니다. 단순 이동평균은 Spotfire 가 잘합니다.

```text
Avg([THICKNESS]) OVER (Intersect([EQP_ID], LastPeriods(5, [MEAS_TIME])))
```

이게 되는 이유는 **각 행의 답이 "최근 5개"라는 고정된 창만 보면 나오기 때문**입니다.
행마다 독립적으로 계산할 수 있습니다.

EWMA 는 다릅니다. **t 시점의 답을 구하려면 t-1 시점의 답이 먼저 있어야 합니다.**
원본 데이터가 아니라 **자기 자신의 이전 결과**를 참조합니다.
이런 재귀적 누적은 창 기반 `OVER` 로 표현할 수 없습니다.

> 표현식 함수가 필요한지 판단하는 기준 하나: **"이 행의 답이 앞 행의 *답*에 의존하는가?"**
> 그렇다면 표현식으로는 거의 안 됩니다.

## 스크립트

```r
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
```

## 핵심 포인트

- **이 예제에는 행 단위 루프가 있습니다. 그리고 그게 맞습니다.**
  다른 예제에서 루프를 피하라고 한 이유는 벡터 연산으로 대체할 수 있었기 때문입니다.
  EWMA 는 원리상 순차 계산이라 대체할 수 없습니다.
  **"루프 금지"가 아니라 "벡터화할 수 있으면 벡터화"** 가 정확한 규칙입니다.
- 데이터가 아주 클 때는 `stats::filter` 로 루프를 없앨 수 있습니다.

  ```r
  s <- as.numeric(filter(ALPHA * x, filter = 1 - ALPHA, method = "recursive", init = x[1]))
  ```

  다만 `filter` 는 **NA 를 만나면 그 뒤가 전부 NA 로 오염됩니다.**
  결측이 있는 실데이터에서는 위 스크립트처럼 직접 도는 편이 안전합니다.
  속도가 문제가 되기 전까지는 읽기 쉬운 쪽을 고르세요.
- **`ALPHA` 를 스크립트 맨 위 상수로 뺐습니다.** 표현식 함수는 인자로 상수를 넘기는 것이
  버전·문맥에 따라 확인이 필요합니다([자주 겪는 문제](../../reference/faq/) 참고).
  가장 확실한 방법은 **상수를 스크립트에 두고, 값이 다른 버전을 별도 이름으로 등록**하는 것입니다
  (`Ewma03`, `Ewma05`). 촌스러워 보여도 실무에서 제일 덜 깨집니다.
- 결측을 만나면 평활값을 **리셋하지 않고 유지**합니다.
  값이 없다는 것과 값이 0이라는 것은 다릅니다. 리셋하면 그래프에 없던 계단이 생깁니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 Real)용 R 스크립트.
input1=값, input2=시각(POSIXct), input3=그룹키

그룹 안에서 시각 순으로 EWMA(alpha=0.3)를 계산해 output 에 담아줘.
- alpha 는 스크립트 상단 상수로
- NA 를 만나면 직전 평활값을 유지 (리셋하지 말 것)
- 첫 유효값이 초기값
- 출력 길이 = 입력 길이, 원래 행 순서 유지
- base R 만
```

## 확인 & 응용

- 원본과 EWMA 를 같은 선 차트에 겹쳐 그려 보세요. `α` 를 0.1 / 0.3 / 0.7 로 바꿔 등록하면
  **평활 강도와 반응 속도의 트레이드오프**가 눈으로 보입니다.
- 검산: 결측이 없는 구간에서 첫 세 값을 손으로 계산해 맞춰 보세요.
- 응용: EWMA 관리도의 관리한계선 `μ ± L·σ·√(α/(2-α))` 을 반환하는 함수를 추가하면
  Spotfire 에서 EWMA 차트가 완성됩니다.

