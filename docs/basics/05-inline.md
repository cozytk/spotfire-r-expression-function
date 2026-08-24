---
title: 5. 인라인 TERR
parent: 기초
nav_order: 5
---

# 5. 인라인 TERR — 등록하지 않고 R 쓰기
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

## 표현식 안에 R 을 직접 쓰기

Spotfire 에는 **등록 없이 표현식 안에서 바로 R 을 실행하는 내장 함수**가 있습니다.

```text
TERR_Real("output <- input1 / input2", [THICKNESS], [TARGET])
```

첫 번째 인자가 **TERR 스크립트 문자열**, 그 뒤가 `input1`, `input2` … 로 들어갈 컬럼입니다.
반환 타입은 함수 이름에 붙어 있습니다.

| 컬럼(비집계) | 집계 | 반환 타입 |
|---|---|---|
| `TERR_Real` | `TERRAggregation_Real` | Real |
| `TERR_Integer` | `TERRAggregation_Integer` | Integer |
| `TERR_String` | `TERRAggregation_String` | String |
| `TERR_Boolean` | `TERRAggregation_Boolean` | Boolean |
| `TERR_DateTime` | `TERRAggregation_DateTime` | DateTime |
| `TERR_TimeSpan` | `TERRAggregation_TimeSpan` | TimeSpan |
| `TERR_Binary` | `TERRAggregation_Binary` | Binary |

집계 쪽 예시입니다.

```text
TERRAggregation_Real("output <- mean(input1)", [THICKNESS])
```

**계약은 등록형 표현식 함수와 완전히 같습니다.**
`TERR_*` 는 입력과 같은 길이의 벡터를, `TERRAggregation_*` 은 스칼라를 돌려줘야 하고,
집계 쪽은 그룹마다 한 번씩 호출됩니다.

## 언제 인라인을 쓰나

### 프로토타이핑

이게 진짜 쓸모입니다. 등록 대화상자를 열고 닫는 왕복 없이
**표현식 편집기 안에서 바로 고쳐 가며** 확인할 수 있습니다.

```text
1. 인라인으로 짜서 값이 맞는지 확인한다
2. 맞으면 그 스크립트를 그대로 복사해 표현식 함수로 등록한다
3. 화면의 표현식을 함수 호출로 바꾼다
```

한 번 쓰고 말 계산이면 1번에서 멈춰도 됩니다.

### 일회성 검산

등록된 함수가 맞는지 확인할 때, 같은 계산을 인라인으로 한 번 더 써서
나란히 놓고 비교하면 검산이 됩니다.

## 인라인의 한계

{: .주의 }
> **인라인은 재사용되지 않습니다.**
> 같은 스크립트가 화면 열 곳에 문자열로 복사되고, 고칠 일이 생기면 열 곳을 다 고쳐야 합니다.
> 게다가 표현식 안의 문자열이라 **어디에 쓰였는지 검색하기도 어렵습니다.**
> 두 번째로 같은 인라인을 쓰게 되는 순간이 **등록할 때**입니다.

그 밖의 실무적 제약입니다.

- 스크립트가 **한 줄 문자열**이라 길어지면 읽기 어렵습니다. 줄바꿈·들여쓰기가 사라집니다.
- 스크립트 안에서 **큰따옴표를 쓸 수 없습니다**(표현식 문자열의 따옴표와 충돌).
  R 문자열은 **작은따옴표**로 쓰세요.

  ```text
  TERR_String("output <- ifelse(input1 > 0, 'OK', 'NG')", [VALUE])
  ```

- 함수 목록에 나타나지 않으므로 **다른 사람은 이런 계산이 있는지 모릅니다.**

## 인라인 → 등록 승격 체크리스트

아래 중 하나라도 해당하면 등록하세요.

- 같은 스크립트를 **두 번째** 쓰고 있다
- 스크립트가 **세 줄** 을 넘는다
- 나 말고 **다른 사람이** 쓸 계산이다
- 결과가 **지표**로 보고된다 (정의가 한 곳에 있어야 한다)

## 프로토타입 예제

이 교안의 [14번 가중평균](../../examples/14-weighted-avg/) 을 인라인으로 먼저 확인해 봅니다.

```text
TERRAggregation_Real("output <- sum(input1*input2)/sum(input2)", [UNIT_PRICE], [QTY])
```

값이 맞는 것을 확인했다면, 결측 방어를 넣은 완성본을 `WeightedAvg` 로 등록하고
화면의 표현식을 이렇게 바꿉니다.

```text
WeightedAvg([UNIT_PRICE], [QTY])
```

**같은 계산이지만, 두 번째 것은 팀 전체가 쓸 수 있는 도구입니다.**
