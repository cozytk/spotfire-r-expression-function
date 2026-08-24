---
title: 데이터셋 안내
parent: 레퍼런스
nav_order: 5
---

# 데이터셋 안내
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

전부 [`scripts/make_datasets.R`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/scripts/make_datasets.R)
로 생성한 **교육용 가상 데이터**입니다. 사내 실제 데이터가 아닙니다.
시드를 고정했으므로 누가 다시 생성해도 같은 파일이 나옵니다.

실습에 필요한 "지저분함"을 의도적으로 넣었습니다.
**결측, 이상치, 0 값(센서 미취득), 표기 흔들림, 숫자가 없는 로그 메시지, 뒤섞인 행 순서.**

## fab_measurement.csv — 공정 계측 (1,800행)

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `MEAS_ID` | String | 계측 ID |
| `MEAS_TIME` | DateTime | 계측 시각 — **시간 순으로 정렬되어 있지 않습니다** |
| `EQP_ID` | String | 설비 (EQP-01 ~ EQP-06) |
| `STEP` | String | 공정 (PC / RMG / CBCMP / ETCH / PHOTO) |
| `RECIPE` | String | 레시피 |
| `LOT_ID` | String | LOT 번호 |
| `THICKNESS` | Real | 계측값 — **결측 4%, 이상치 2%, 0값 1%** |
| `TARGET` | Real | 공정 목표값 |
| `USL` / `LSL` | Real | 규격 상한 / 하한 |

- 설비마다 드리프트 크기가 다릅니다. **EQP-03 과 EQP-06 이 크게 밀립니다.**
- 쓰이는 예제: 01 · 02 · 05 · 07 · 08 · 09 · 16 · 17 · 18 · 19

## equipment_alarm.csv — 설비 알람 로그 (700행)

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `ALARM_TIME` | DateTime | 발생 시각 |
| `EQP_ID` | String | 설비 |
| `ALARM_CODE` | String | 알람 코드 |
| `SEVERITY` | String | CRIT / WARN / INFO |
| `STATE` | String | RUN / IDLE / DOWN — **연속 구간을 이루도록 생성** |
| `MESSAGE` | String | 한글 메시지. `PRESSURE=17.24` 형태의 값이 들어 있거나, **숫자가 아예 없음** |
| `OWNER` | String | 담당자 (한글 이름) |

- 쓰이는 예제: 04 · 06 · 10 · 13

## lot_master.csv — LOT 마스터 (180행)

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `LOT_ID` | String | LOT 번호 |
| `PRODUCT_RAW` | String | 제품명 — **표기 흔들림과 오타 포함** (`NADN-V8`, `dram-d5x` 등 17종) |
| `LINE` | String | 라인 |
| `OWNER` | String | 담당자 |
| `PRIORITY` | String | HOT / NORMAL / LOW |
| `START_DATE` / `DUE_DATE` | Date | 착수일 / 납기일 |

- 실제 제품은 6종인데 표기는 17종입니다. 정규화 전에는 집계가 잘게 쪼개집니다.
- 쓰이는 예제: 11 · 12

## site_location.csv — 사이트 좌표 (24행)

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `SITE` / `SITE_NAME` | String | 사이트 코드 / 한글 이름 |
| `LAT` / `LON` | Real | 위도 / 경도 — **2개 사이트는 위도가 결측** |
| `HUB_LAT` / `HUB_LON` | Real | 허브 좌표 (모든 행 동일) |

- 쓰이는 예제: 03

## sales_orders.csv — 수주 이력 (600행)

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `ORDER_DATE` | Date | 수주일 |
| `REGION` | String | 국내 / 북미 / 유럽 / 중화권 / 동남아 |
| `PRODUCT` | String | 제품 |
| `SALES_REP` | String | 담당자 |
| `QTY` | Integer | 수량 — 로그정규분포라 **편차가 큽니다**(가중평균 예제용) |
| `UNIT_PRICE` | Real | 단가 — **12건 결측** |
| `DISCOUNT_RATE` | Real | 할인율 |
| `LEAD_TIME_DAYS` | Integer | 리드타임 — **수량과 약한 양의 상관**을 심어 두었습니다 |

- 쓰이는 예제: 14 · 15

## 다시 생성하기

```bash
Rscript scripts/make_datasets.R
```

## Spotfire 로 불러오기

CSV 를 열 때 아래 두 가지만 확인하세요.

1. **`MEAS_TIME`, `ALARM_TIME` 이 DateTime 으로 인식되는가** — String 이면 R 에서 POSIXct 가 아니라 character 로 들어옵니다
2. **`START_DATE`, `DUE_DATE`, `ORDER_DATE` 가 Date 로 인식되는가**

인식이 잘못되면 날짜를 다루는 예제(05 · 06 · 08 · 12 · 16)가 동작하지 않습니다.
컬럼 속성에서 데이터 타입을 바꿔 주세요.
