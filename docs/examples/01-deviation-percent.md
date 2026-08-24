---
title: "01. 편차율(%) — 표현식 함수의 계약 익히기"
parent: 예제 모음
nav_order: 1
---

# 01. 편차율(%) — 표현식 함수의 계약 익히기
{: .no_toc }

**난이도** ★☆☆ · **Level 1 · 계약 익히기** · 컬럼 함수 (Column function)

input1·input2·output 이라는 세 단어가 표현식 함수의 전부입니다. 가장 작은 함수로 등록 절차를 한 번 통과해 봅니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/01_deviation_percent.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `DeviationPercent` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[TARGET]` |

```text
DeviationPercent([THICKNESS], [TARGET])
```

---

## 시나리오

측정값이 목표값에서 몇 % 벗어났는지를 계산합니다.
`(측정값 - 목표값) / 목표값 × 100`, 그게 전부입니다.

## 이 예제로 배우는 것

솔직하게 말하면 **이 계산은 표현식 함수로 만들 필요가 없습니다.**
Spotfire 계산된 컬럼에 `([THICKNESS] - [TARGET]) / [TARGET] * 100` 라고 쓰면 끝입니다.

그런데도 1번으로 넣은 이유는, 표현식 함수에서 **계산보다 계약이 훨씬 중요하기** 때문입니다.
계약은 딱 세 가지입니다.

| 규칙 | 내용 |
|---|---|
| 입력 이름 | 표현식에 넘긴 순서대로 **`input1`, `input2`, `input3` …** 이 된다 |
| 출력 이름 | 결과는 반드시 **`output`** 이라는 변수에 담는다 |
| 출력 길이 | 컬럼 함수는 **입력과 길이가 같아야** 한다 |

이 세 가지를 어기면 계산이 아무리 맞아도 함수는 동작하지 않습니다.
반대로 이 세 가지만 지키면 나머지는 **평범한 R 코드**입니다.

## 스크립트

```r
# 규격 중심값 대비 편차율(%)
#
#   input1 = 측정값 컬럼   input2 = 목표값 컬럼
#   output = 편차율(%). 입력과 길이가 같은 numeric 벡터여야 한다.

output <- (input1 - input2) / input2 * 100
```

## 등록하고 써 보기

1. **데이터 > 데이터 함수 속성 > 표현식 함수 탭 > 새로 만들기**
2. 위 표대로 이름·함수 유형·반환 타입을 채우고 스크립트를 붙여 넣습니다
3. **삽입 > 계산된 컬럼** 에서 이렇게 씁니다

```text
DeviationPercent([THICKNESS], [TARGET])
```

첫 번째로 넘긴 `[THICKNESS]` 가 `input1`, 두 번째 `[TARGET]` 이 `input2` 입니다.

## 핵심 포인트

- **`input1` 은 값 하나가 아니라 컬럼 전체(벡터)입니다.**
  R 에서 `(vec - vec) / vec` 는 원소별로 계산되므로 반복문이 필요 없습니다.
  표현식 함수를 처음 쓰는 사람이 가장 자주 하는 실수가 `for` 문을 도는 것입니다.
- **함수 이름은 Spotfire 표현식 전역에서 유일해야 합니다.**
  `Round`, `Avg` 처럼 내장 함수와 겹치는 이름은 피하세요.
  실무에서는 `XX_` 같은 짧은 접두사를 팀 규칙으로 정해 두면 충돌도 없고 목록에서 찾기도 쉽습니다.
- **Description 칸을 비워 두지 마세요.** 표현식 함수는 인자에 **이름이 없습니다.**
  `input1` 이 측정값인지 목표값인지 알려 주는 곳은 설명문뿐입니다.
  `DeviationPercent(측정값, 목표값) → 편차율(%)` 처럼 인자 순서를 반드시 적어 두세요.

{: .주의 }
> 목표값이 0 인 행이 하나라도 있으면 결과는 `Inf` 가 됩니다.
> 이 예제 데이터의 `TARGET` 은 0 이 없지만, 실무 데이터는 다릅니다.
> 방어하는 방법은 [02번](../02-safe-div/) 에서 다룹니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire 표현식 함수(TERR, 컬럼 함수)용 R 스크립트를 써줘.
입력은 input1(측정값), input2(목표값) 두 개의 numeric 벡터고
결과는 output 변수에 (input1-input2)/input2*100 을 담아줘.
길이는 input1 과 같아야 해. base R 만 쓰고 패키지는 쓰지 마.
```

마지막 두 줄이 핵심입니다. **길이 계약**과 **base R 제약**을 안 적으면
AI 는 `dplyr` 을 쓰거나 data.frame 을 반환하는 코드를 곧잘 내놓습니다.

## 확인 & 응용

- 편차율이 `±3%` 를 넘는 행이 몇 개인지 세어 보세요. 필터 하나면 됩니다.
- `USL`/`LSL` 을 함께 넘겨서 **규격 폭 대비 위치**(-1 ~ +1)를 반환하도록 바꿔 보세요.
  인자가 4개가 되고, `input3`·`input4` 가 늘어납니다.

