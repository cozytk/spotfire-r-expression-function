---
title: "06. 연속 구간에 번호 매기기 — 세션화"
parent: 예제 모음
nav_order: 6
---

# 06. 연속 구간에 번호 매기기 — 세션화
{: .no_toc }

**난이도** ★★☆ · **Level 2 · 컬럼 전체를 보는 계산** · 컬럼 함수 (Column function)

RUN/IDLE/DOWN 이 이어지는 덩어리마다 고유 번호를 붙입니다. 이 번호 하나로 '몇 번 멈췄나', '한 번 멈추면 얼마나 오래 가나'가 전부 풀립니다.

사용 데이터: [`equipment_alarm.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/equipment_alarm.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/06_session_id.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `SessionId` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Integer` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[STATE]` |
| `input2` | `[ALARM_TIME]` |
| `input3` | `[EQP_ID]` |

```text
SessionId([STATE], [ALARM_TIME], [EQP_ID])
```

---

## 시나리오

설비 상태 로그가 시간 순으로 쌓여 있습니다.

```text
06:26  EQP-02  DOWN
06:41  EQP-02  DOWN
07:05  EQP-02  DOWN     ← 여기까지가 다운 1회
07:20  EQP-02  RUN
07:52  EQP-02  RUN
08:10  EQP-02  DOWN     ← 여기부터 다운 2회
```

알고 싶은 것은 "DOWN 행이 몇 개인가"가 아니라 **"몇 번 멈췄고, 한 번 멈추면 얼마나 오래 가는가"** 입니다.
이걸 알려면 **이어지는 덩어리마다 고유 번호**가 필요합니다.

번호만 붙으면 나머지는 Spotfire 가 다 합니다.
`SessionId` 로 그룹핑해서 `Max(시각) - Min(시각)` 하면 구간 길이, `UniqueCount` 하면 발생 횟수입니다.

## 왜 표현식으로는 어려운가

이건 Spotfire 표현식으로 **사실상 불가능한 계산**입니다.

`Previous()` 로 직전 행과 비교해 "바뀌었다" 플래그까지는 만들 수 있습니다.
하지만 그 다음이 막힙니다. **플래그를 처음부터 누적해 세는 것**,
즉 `cumsum` 에 해당하는 동작을 행 순서를 따라 수행할 방법이 마땅치 않습니다.

R 에서는 `cumsum(changed)` 한 줄입니다.
`c(TRUE, s[-1] != s[-length(s)])` 라는 관용구와 함께 **통째로 외워 둘 가치가 있습니다.**

## 스크립트

```r
# 상태가 바뀔 때마다 1씩 증가하는 연속 구간 번호
#
#   input1 = 상태 컬럼   input2 = 정렬 기준 시각   input3 = 그룹 키
#   output = 구간 번호(Integer). 그룹이 달라도 번호가 겹치지 않는다.

state <- as.character(input1)
tkey <- as.numeric(input2)
grp <- as.character(input3)

output <- rep(NA_integer_, length(state))
offset <- 0L

for (g in unique(grp)) {
  idx <- which(grp == g)
  idx <- idx[order(tkey[idx])]
  s <- state[idx]

  # 앞 행과 값이 달라지는 지점이 새 구간의 시작이다
  changed <- c(TRUE, s[-1] != s[-length(s)])
  changed[is.na(changed)] <- TRUE            # 결측은 새 구간으로 본다

  output[idx] <- offset + cumsum(changed)
  offset <- offset + sum(changed)
}

output <- as.integer(output)
```

## 핵심 포인트

- `s[-1]` 은 첫 원소를 뺀 것, `s[-length(s)]` 는 마지막 원소를 뺀 것입니다.
  둘을 비교하면 **"각 행과 그 앞 행"** 비교가 벡터 한 번으로 끝납니다.
  맨 앞에 `TRUE` 를 붙이는 이유는 첫 행이 언제나 새 구간의 시작이기 때문입니다.
- `rle()` 를 써도 같은 일을 합니다. `rep(seq_along(r$lengths), r$lengths)` 형태인데,
  구간 길이까지 함께 필요할 때 편합니다. 여기서는 `cumsum` 쪽이 짧습니다.
- **`offset` 으로 그룹마다 번호를 이어 붙였습니다.**
  이렇게 하지 않으면 설비가 달라도 같은 번호가 생겨서,
  Spotfire 에서 `SessionId` 하나로 그룹핑할 때 **다른 설비의 구간이 섞입니다.**
- 반환 타입이 Integer 이므로 마지막에 `as.integer()` 로 맞춰 줍니다.
  R 의 `cumsum` 결과는 상황에 따라 double 이 될 수 있습니다.

{: .팁 }
> 같은 패턴으로 **"연속 N회 이상 불량"**, **"이전 이벤트와 30분 이상 벌어지면 새 세션"** 도 만듭니다.
> 후자는 조건을 `changed <- c(TRUE, diff(tkey_sorted) > 1800)` 로 바꾸면 됩니다.
> 웹 로그 세션화, 알람 폭주 묶기, 배치 구간 나누기가 전부 이 한 줄의 변주입니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 Integer)용 R 스크립트.
input1=상태(character), input2=시각(POSIXct), input3=설비ID(character)

그룹(설비) 안에서 시각 순으로 정렬한 뒤, 상태가 바뀔 때마다 1씩 증가하는
연속 구간 번호를 output 에 담아줘.
- 그룹이 달라도 번호가 절대 겹치지 않게 (offset 누적)
- 원래 행 순서 유지, 출력 길이 = 입력 길이
- 결측 상태는 새 구간으로 취급
- as.integer 로 마무리, base R 만
```

## 확인 & 응용

- `SessionId` 로 그룹핑한 막대 차트에서 **한 구간 안의 상태가 전부 같은지** 확인하세요.
  하나라도 섞여 있으면 정렬이나 offset 이 틀린 것입니다.
- `Max([ALARM_TIME]) - Min([ALARM_TIME])` 로 구간 길이를 구해 **DOWN 지속시간 분포**를 그려 보세요.
- 응용: 구간의 **순번**(설비별 몇 번째 다운인지)을 반환하는 함수, 구간 내 **행 수**를 되붙이는 함수.

