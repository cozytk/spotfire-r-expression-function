---
title: 2. 등록하기
parent: 기초
nav_order: 2
---

# 2. 등록하기
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

## 어디에서 등록하나

**데이터 > 데이터 함수 속성 > [표현식 함수] 탭 > 새로 만들기**

(영문 UI: `Data > Data function properties > Expression Functions > New`.
버전에 따라 `편집(Edit) > 데이터 함수 속성` 아래에 있기도 합니다.)

{: .주의 }
> **데이터 함수를 등록하는 메뉴와 다릅니다.**
> `도구 > 데이터 함수 등록`(Register Data Functions)은 데이터 함수용입니다.
> 표현식 함수는 **데이터 함수 속성 대화상자 안의 별도 탭**에 있습니다.
> 이 둘을 헷갈려서 "메뉴가 없다"고 하는 경우가 흔합니다.

## 대화상자의 여섯 칸

| 칸 | 무엇을 넣나 | 실전 조언 |
|---|---|---|
| **Name** (이름) | 표현식에서 부를 이름 | 내장 함수와 겹치지 않게. 팀 접두사를 권장 |
| **Function type** (함수 유형) | `Column function` 또는 `Aggregation function` | 이 선택이 스크립트의 계약을 결정한다 |
| **Description** (설명) | 함수 설명 | **인자 순서를 반드시 여기 적는다** |
| **Script** (스크립트) | TERR(R) 코드 | `input1`… 을 읽고 `output` 에 담는다 |
| **Return type** (반환 타입) | Spotfire 데이터 타입 | R 이 돌려주는 타입과 맞아야 한다 |
| **Category** (범주) | 함수 목록에서의 분류 | 팀 이름이나 용도로 통일해 두면 찾기 쉽다 |

### Name — 이름 규칙

표현식 함수는 **표현식 언어의 전역 이름 공간**에 들어갑니다.

```text
좋음   Fab_Cpk, WeightedAvg, BusinessDays, SlopePerHour
나쁨   Round, Avg, Rank            (내장 함수와 충돌)
나쁨   calc, tmp, test2            (목록에서 무엇인지 알 수 없음)
```

**단위와 정의를 이름에 넣으세요.** `Slope` 보다 `SlopePerHour` 가 낫습니다.
나중에 아무도 "이 기울기 단위가 뭐죠?"라고 물어보지 않습니다. 그냥 잘못 씁니다.

### Function type — 두 가지뿐

| 유형 | 스크립트가 받는 것 | 돌려줘야 하는 것 | 쓰이는 자리 |
|---|---|---|---|
| **Column function** | 컬럼 전체 | **같은 길이**의 벡터 | 계산된 컬럼, 사용자 지정 표현식 |
| **Aggregation function** | **한 그룹**의 값들 | **스칼라 하나** | 시각화 축 등 집계가 놓이는 자리 |

집계 함수는 **그룹마다 한 번씩 호출**됩니다. 그룹을 나누는 일은 Spotfire 가 합니다.
스크립트에는 그룹 개념이 아예 등장하지 않습니다. 자세한 것은 [3장](../03-contract/).

### Description — 여기를 비우면 안 되는 이유

표현식 함수의 인자에는 **이름이 없습니다.** `input1`, `input2` 는 순서일 뿐입니다.
사용자가 함수 목록에서 보는 유일한 설명이 이 칸입니다.

```text
GeoDistanceKm(위도1, 경도1, 위도2, 경도2) → 두 지점의 직선거리(km)
- 좌표는 도(degree) 단위. 하버사인 공식.
- 좌표가 하나라도 비어 있으면 빈 값 반환.
```

이렇게 적어 두지 않으면 **인자 순서를 바꿔 넣어도 오류 없이 틀린 값**이 나옵니다.

### Return type — R 타입과 맞추기

| 반환 타입 | R 에서 돌려줘야 하는 것 |
|---|---|
| `Real` / `SingleReal` / `Currency` | `numeric` |
| `Integer` | `integer` (`as.integer()` 로 명시) |
| `String` | `character` |
| `Boolean` | `logical` |
| `DateTime` / `Date` / `Time` | `POSIXct` (UTC) |
| `TimeSpan` | `difftime` |

자세한 매핑과 함정은 [4장](../04-datatypes/) 에 있습니다.

### Category — 목록에서 찾게 만들기

기본값을 그냥 두면 통계 함수들 사이에 섞여 찾기 어렵습니다.
`사내 공통`, `공정 지표`, `품질` 처럼 **팀에서 합의한 범주 이름**을 쓰세요.
사용자는 함수 이름을 몰라도 범주를 펼쳐 보면 발견할 수 있습니다.

## 등록 후 쓰기

**삽입 > 계산된 컬럼**, 또는 시각화 축의 **사용자 지정 표현식**에서 이름을 그대로 씁니다.

```text
DeviationPercent([THICKNESS], [TARGET])
```

인자 자리에는 **컬럼뿐 아니라 표현식**도 넣을 수 있습니다.

```text
WeightedAvg([UNIT_PRICE] * (1 - [DISCOUNT_RATE]), [QTY])
```

## 첫 함수를 등록해 보기 (5분)

1. `data/fab_measurement.csv` 를 Spotfire 에 불러옵니다
2. **데이터 > 데이터 함수 속성 > 표현식 함수 > 새로 만들기**
3. 이렇게 채웁니다

   | 칸 | 값 |
   |---|---|
   | Name | `DeviationPercent` |
   | Function type | Column function |
   | Return type | Real |
   | Category | 사내 공통 |
   | Description | `DeviationPercent(측정값, 목표값) → 편차율(%)` |

4. 스크립트 칸에 붙여 넣습니다

   ```r
   output <- (input1 - input2) / input2 * 100
   ```

5. 확인을 누르고 **삽입 > 계산된 컬럼** 에서

   ```text
   DeviationPercent([THICKNESS], [TARGET])
   ```

값이 나오면 성공입니다. 나머지 18개 예제는 **이 절차의 반복**입니다.
([01번 예제](../../examples/01-deviation-percent/))

{: .확인필요 }
> **등록한 함수가 어디에 저장되고 어떻게 공유되는지**는 버전·배포 환경에 따라 다릅니다.
> 다른 분석 파일에서도 보이는지, 라이브러리에 올릴 수 있는지는
> **새 분석을 하나 열어 함수 목록을 확인**하는 것이 가장 확실합니다.
> 조직 배포 방법은 [자주 겪는 문제](../../reference/faq/) 를 참고하세요.
