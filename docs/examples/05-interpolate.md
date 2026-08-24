---
title: "05. 결측 선형 보간 — 컬럼 전체를 보는 계산"
parent: 예제 모음
nav_order: 5
---

# 05. 결측 선형 보간 — 컬럼 전체를 보는 계산
{: .no_toc }

**난이도** ★★☆ · **Level 2 · 컬럼 전체를 보는 계산** · 컬럼 함수 (Column function)

앞뒤 값을 보고 빈 곳을 메웁니다. 컬럼 함수가 '한 행'이 아니라 '컬럼 전체'를 받는다는 사실이 처음으로 무기가 되는 예제입니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/05_interpolate.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `InterpolateBy` |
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
InterpolateBy([THICKNESS], [MEAS_TIME], [EQP_ID])
```

---

## 시나리오

계측값의 4% 가 비어 있습니다. 센서 통신 실패, 재작업, 스킵 — 이유는 여러 가지입니다.
빈칸이 있으면 추세선이 끊기고 이동평균이 무너집니다.

**앞뒤 시각의 값을 이어 직선으로 채웁니다.** 단, 설비가 다르면 이어서는 안 됩니다.

## 왜 표현식으로는 어려운가

Spotfire 표현식으로 결측을 채울 때 쓸 수 있는 것은 사실상 **상수 대치** 입니다.

```text
If([THICKNESS] is null, Avg([THICKNESS]) OVER ([EQP_ID]), [THICKNESS])
```

평균으로 메우는 것이지 **보간이 아닙니다.** 드리프트가 있는 공정에서 평균 대치는
추세를 평평하게 만들어 버립니다. 직전 값(LOCF)조차 `Previous()` 로는
"직전 행"만 볼 수 있어서, **연속으로 비어 있으면 거기서 끝납니다.**

R 의 `approx()` 는 이 문제를 한 줄로 끝냅니다. 연속 결측이 몇 개든 상관없습니다.

## 스크립트

```r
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
```

## 핵심 포인트

- **컬럼 함수는 컬럼 전체를 한 번에 받습니다.** 그래서 "이 행의 앞뒤"를 볼 수 있습니다.
  이게 행 단위 표현식과 결정적으로 다른 점이고, 표현식 함수를 쓰는 진짜 이유입니다.
- **행 순서를 믿지 마세요.** Spotfire 는 테이블의 저장 순서대로 컬럼을 넘겨줄 뿐,
  시간 순으로 정렬해 주지 않습니다.
  **정렬 기준 컬럼을 반드시 인자로 함께 받아 스크립트 안에서 정렬**해야 합니다.
  이 예제 데이터는 일부러 시간 순이 아니게 섞어 두었습니다.
- **정렬한 뒤에는 원래 자리에 돌려놓아야 합니다.**
  `output[idx] <- ...` 형태로 **인덱스에 대입**하면 원래 행 순서가 그대로 유지됩니다.
  정렬된 결과를 그냥 `output <- ...` 로 반환하면 **값이 통째로 어긋납니다.**
  오류가 안 나기 때문에 발견하기까지 오래 걸리는 종류의 버그입니다.
- **그룹 단위 루프는 괜찮습니다.** 금지해야 할 것은 *행 단위* 루프입니다.
  설비 6개면 루프는 6번 돕니다. 180만 행이어도 6번입니다.
- `sum(ok) < 2` 방어를 빼면, 유효값이 하나뿐인 설비에서 `approx` 가 오류를 냅니다.
  **표본 부족은 조용히 원본을 유지**하는 쪽이 안전합니다.

{: .주의 }
> 보간은 **없는 데이터를 만들어 내는 일** 입니다.
> 원본 컬럼을 덮어쓰지 말고 새 컬럼으로 만들고, 이름에 흔적을 남기세요(`THICKNESS_FILLED`).
> 어느 행이 보간된 값인지 알 수 있도록 `Is [THICKNESS] null` 플래그 컬럼도 같이 두는 것을 권합니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 Real)용 R 스크립트.
input1=값(numeric), input2=시각(POSIXct), input3=그룹키(character)
그룹 안에서 시각 순으로 정렬해 NA 를 선형 보간(approx, rule=2)해줘.

반드시 지킬 것:
- 출력 길이 = 입력 길이, 그리고 원래 행 순서 유지 (인덱스 대입으로)
- 그룹 단위 for 는 허용, 행 단위 루프 금지
- 유효값이 2개 미만인 그룹은 원본 유지
- base R 만 (zoo, tidyr 금지)
```

## 확인 & 응용

- 보간 전후로 **행 수가 같은지**, 그리고 원래 값이 있던 행의 값이 **바뀌지 않았는지**
  두 가지를 확인하세요. 정렬 복원을 틀리면 두 번째에서 걸립니다.
- 설비별 산점도에 원본과 보간값을 겹쳐 그려 보세요. 채워진 점이 직선 위에 놓입니다.
- 응용: `method = "constant"` 로 바꾸면 **직전 값 유지(LOCF)** 가 됩니다.
  계단형 데이터(설정값, 레시피 파라미터)에는 이쪽이 맞습니다.

