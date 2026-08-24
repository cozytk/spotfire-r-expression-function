---
title: "17. 공정능력지수 Cpk — 규격을 인자로 받는 집계"
parent: 예제 모음
nav_order: 17
---

# 17. 공정능력지수 Cpk — 규격을 인자로 받는 집계
{: .no_toc }

**난이도** ★★☆ · **Level 4 · 집계 함수** · 집계 함수 (Aggregation function)

품질 지표의 대표 선수. 규격 같은 '행마다 같은 값'을 집계 함수에서 어떻게 받아야 하는지가 진짜 주제입니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/17_cpk.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `Cpk` |
| 함수 유형 (Function type) | 집계 함수 (Aggregation function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[USL]` |
| `input3` | `[LSL]` |

```text
Cpk([THICKNESS], [USL], [LSL])
```

{: .참고 }
> 그룹은 스크립트가 아니라 **Spotfire 가 정합니다.** 이 예제 화면에서는 축을 `EQP_ID` 로 잡았고, 스크립트는 그 그룹 수만큼 호출됩니다.

---

## 시나리오

공정능력지수 Cpk 를 설비별로 봅니다.

```text
Cpk = min(USL - μ, μ - LSL) / (3σ)
```

보통 1.33 이상이면 양호, 1.0 미만이면 개선 대상으로 봅니다.

## 왜 표현식으로는 어려운가

표현식으로도 못 쓸 것은 없습니다.

```text
Min(Avg([USL]) - Avg([THICKNESS]), Avg([THICKNESS]) - Avg([LSL]))
  / (3 * StdDev([THICKNESS]))
```

문제는 이 식이 **읽는 사람에게 Cpk 로 보이지 않는다**는 것입니다.
`USL` 에 `Avg` 를 씌운 이유(집계 문맥이라 어쩔 수 없어서)를 설명해야 하고,
표본 부족 방어와 σ=0 방어를 넣으면 식이 두 배가 됩니다.
그리고 이 식은 화면마다 복사됩니다.

`Cpk([THICKNESS], [USL], [LSL])` 이라고 쓰여 있으면 **누구나 읽을 수 있습니다.**

## 스크립트

```r
# 공정능력지수 Cpk (그룹별)
#
#   input1 = 측정값   input2 = 규격상한(USL)   input3 = 규격하한(LSL)
#   output = Cpk 스칼라. 표본이 부족하거나 규격이 그룹 안에서 하나로 정해지지 않으면 NA.

x <- as.numeric(input1)
usl <- unique(as.numeric(input2)[!is.na(input2)])
lsl <- unique(as.numeric(input3)[!is.na(input3)])

x <- x[!is.na(x) & x > 0]                 # 0 은 센서 미취득이므로 제외

if (length(usl) != 1 || length(lsl) != 1 || length(x) < 30) {
  # 규격이 섞인 그룹(공정이 다른 설비를 한 축에 묶은 경우)은 계산하면 안 된다
  output <- NA_real_
} else {
  s <- sd(x)
  m <- mean(x)
  output <- if (is.na(s) || s == 0) NA_real_
            else round(min(usl - m, m - lsl) / (3 * s), 4)
}
```

## 핵심 포인트

- **"행마다 같은 값"도 벡터로 들어옵니다.** `USL` 은 모든 행에 같은 값이 들어 있지만,
  집계 함수의 `input2` 는 **그 그룹의 행 수만큼 반복된 벡터**입니다.
  그래서 `unique()` 로 하나만 꺼내야 합니다.
- **`input2[1]` 로 대충 꺼내지 마세요.** 축을 다르게 잡아 **규격이 다른 공정이 한 그룹에 섞이면**
  첫 행의 규격으로 전체를 계산해 버립니다. 오류도 경고도 없이 나오는 그럴듯한 숫자,
  이게 품질 지표에서 가장 위험한 실패입니다.
  `length(usl) != 1` 이면 **계산을 거부**하는 편이 옳습니다.
- **표본 30개 하한.** 표본 5개짜리 Cpk 는 숫자가 나오지만 아무 의미가 없습니다.
  통계 지표를 함수로 만들 때는 **"계산하지 않을 조건"을 먼저 정하세요.**
- Cpk 는 **σ 추정 방식**에 따라 값이 달라집니다. 여기서는 전체 표준편차(`sd`)를 썼는데,
  엄밀한 SPC 에서는 군내 변동(이동범위 기반 `MR̄/1.128`)을 씁니다.
  후자를 쓰면 이름을 `CpkWithin` 으로 나눠 등록하세요.
  **같은 이름의 지표가 두 가지 정의를 갖는 것이 현장 혼선의 주된 원인**입니다.

{: .참고 }
> `Ppk`(성능지수)는 같은 식에 전체 표준편차를 쓰는 것으로, 이 스크립트가 계산하는 것이
> 엄밀히는 Ppk 에 가깝습니다. **함수 이름과 설명에 어떤 정의인지 반드시 적어 두세요.**
> 품질 지표는 정의를 밝히지 않으면 숫자가 맞아도 신뢰를 잃습니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(집계 함수, 반환 Real)용 R 스크립트.
input1=측정값, input2=USL, input3=LSL — 모두 한 그룹의 벡터.
(USL/LSL 은 행마다 같은 값이 반복되어 들어옴)

Cpk = min(USL-mean, mean-LSL) / (3*sd) 를 output 에 스칼라로 담아줘.
- USL/LSL 은 unique() 로 꺼내고, 그룹 안에서 값이 2종류 이상이면 계산하지 말고 NA
- 측정값이 0 이거나 NA 인 행 제외
- 유효 표본 30개 미만이면 NA
- sd 가 0이면 NA
- base R 만
```

## 확인 & 응용

- 설비별 히스토그램에 규격선을 그어 놓고 Cpk 와 대조하세요.
  **규격 안에 넉넉히 들어와 있는데 Cpk 가 낮다면** 중심이 치우쳤다는 뜻입니다.
- Cp(중심 이탈을 무시한 지수)도 함께 만들어 두면 **`Cp` 는 높은데 `Cpk` 가 낮은 설비**
  = 산포는 괜찮은데 중심이 밀린 설비를 바로 찾을 수 있습니다. 조치 방법이 다릅니다.
- 응용: 규격을 컬럼이 아니라 **문서 속성**으로 바꾸고 싶다면, 표현식 함수의 인자로
  상수를 넘기는 방식이 환경마다 다르므로 [자주 겪는 문제](../../reference/faq/) 를 먼저 확인하세요.

