# examples/ 의 예제를 교안 사이트 페이지(docs/examples/*.md)로 옮깁니다.
#
#   Rscript scripts/build_docs.R
#
# 예제 하나가 (설명 .md + 실행 코드 .R) 두 파일이고, 이 스크립트가 그것을 한 장으로 합칩니다.
# 코드는 항상 .R 원본에서 가져오므로 교안과 실제 코드가 어긋날 수 없습니다.

source(file.path(dirname(sub("^--file=", "",
  grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1])), "common.R"))

REPO <- "https://github.com/cozytk/spotfire-r-expression-function"
OUT <- file.path(DOCS_DIR, "examples")

LEVEL_NAMES <- c(
  "1" = "Level 1 · 계약 익히기",
  "2" = "Level 2 · 컬럼 전체를 보는 계산",
  "3" = "Level 3 · 문자열과 시간",
  "4" = "Level 4 · 집계 함수",
  "5" = "Level 5 · 운영"
)

KIND_LABEL <- c(column = "컬럼 함수 (Column function)",
                aggregation = "집계 함수 (Aggregation function)")

setting_table <- function(ex) {
  m <- ex$meta
  args <- ex$args
  arg_rows <- paste0(
    "| `input", seq_along(args), "` | `[", args, "]` |",
    collapse = "\n"
  )
  paste0(
    "| 항목 | 값 |\n|---|---|\n",
    "| 이름 (Name) | `", m$name, "` |\n",
    "| 함수 유형 (Function type) | ", KIND_LABEL[[m$kind]], " |\n",
    "| 반환 타입 (Return type) | `", m$returns, "` |\n",
    "| 범주 (Category) | ", m$category, " |\n\n",
    "**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.\n\n",
    "| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |\n|---|---|\n", arg_rows, "\n\n",
    "```text\n", m$call, "\n```\n",
    if (identical(m$kind, "aggregation"))
      paste0("\n{: .참고 }\n> 그룹은 스크립트가 아니라 **Spotfire 가 정합니다.** ",
             "이 예제 화면에서는 축을 `", m$group, "` 로 잡았고, ",
             "스크립트는 그 그룹 수만큼 호출됩니다.\n")
    else ""
  )
}

render_page <- function(ex, nav_order) {
  m <- ex$meta
  body <- sub("\\{\\{CODE\\}\\}", paste0("```r\n", ex$code, "\n```"), ex$body)
  if (!grepl("```r", body, fixed = TRUE)) {
    body <- paste0(body, "\n\n## 스크립트\n\n```r\n", ex$code, "\n```")
  }

  num <- sprintf("%02d", ex$number)
  paste0(
    "---\n",
    "title: \"", num, ". ", m$title, "\"\n",
    "parent: 예제 모음\n",
    "nav_order: ", nav_order, "\n",
    "---\n\n",
    "# ", num, ". ", m$title, "\n{: .no_toc }\n\n",
    "**난이도** ", m$difficulty, " · **", LEVEL_NAMES[[m$level]], "** · ",
    KIND_LABEL[[m$kind]], "\n\n",
    m$summary, "\n\n",
    "사용 데이터: [`", m$data, "`](", REPO, "/blob/main/data/", m$data, ") · ",
    "[스크립트 원본](", REPO, "/blob/main/examples/", ex$slug, ".R)\n\n",
    "<details markdown=\"block\">\n  <summary>목차</summary>\n\n1. TOC\n{:toc}\n\n</details>\n\n",
    "### 등록 설정\n{: .no_toc }\n\n",
    setting_table(ex),
    "\n---\n\n",
    body, "\n"
  )
}

render_index <- function(examples) {
  levels <- unique(vapply(examples, function(e) e$meta$level, ""))
  sections <- character(0)
  for (lv in levels[order(as.integer(levels))]) {
    sections <- c(sections, paste0("\n## ", LEVEL_NAMES[[lv]], "\n"),
                  "| # | 예제 | 유형 | 난이도 | 무엇을 배우나 |", "|---|---|---|---|---|")
    for (ex in Filter(function(e) e$meta$level == lv, examples)) {
      kind_short <- if (ex$meta$kind == "column") "컬럼" else "집계"
      sections <- c(sections, paste0(
        "| ", sprintf("%02d", ex$number), " | [", ex$meta$title, "](./",
        gsub("_", "-", ex$slug), "/) | ", kind_short, " | ", ex$meta$difficulty,
        " | ", ex$meta$summary, " |"))
    }
  }

  paste0(
    "---\ntitle: 예제 모음\nnav_order: 4\nhas_children: true\n---\n\n",
    "# 예제 모음\n{: .no_toc }\n\n",
    "모두 **실제로 실행해 검증한 코드**입니다. `data/` 의 CSV 를 Spotfire 에 불러온 뒤\n",
    "스크립트를 표현식 함수의 [스크립트] 칸에 그대로 붙여 넣으면 동작합니다.\n\n",
    "각 예제는 같은 형식입니다.\n\n",
    "1. **시나리오** — 어떤 업무 상황인가\n",
    "2. **왜 표현식으로는 어려운가** — 함수로 만들 이유가 정말 있는가\n",
    "3. **등록 설정** — 이름 / 함수 유형 / 반환 타입 / 인자 순서\n",
    "4. **스크립트** — 붙여 넣어 바로 쓰는 코드\n",
    "5. **핵심 포인트** — 이 코드에서 반드시 이해하고 넘어갈 것\n",
    "6. **이렇게 물어보세요** — 같은 결과를 AI 에게 얻어내는 프롬프트\n",
    "7. **확인 & 응용** — 검산 방법과 다음 과제\n",
    paste(sections, collapse = "\n"), "\n\n",
    "---\n\n## 난이도 표기\n\n",
    "| 표기 | 의미 |\n|---|---|\n",
    "| ★☆☆ | R 을 처음 봐도 따라갈 수 있음 |\n",
    "| ★★☆ | 함수 한두 개의 동작을 이해해야 함 |\n",
    "| ★★★ | 여러 개념이 조합됨 — 프롬프트로 얻고 검증하는 연습에 적합 |\n"
  )
}

# prompts/ 의 지침 파일을 교안의 '지침 파일' 장으로 옮긴다.
# 붙여 넣을 본문은 원본에서 그대로 가져오므로 교안과 지침이 어긋날 수 없다.
render_guide <- function() {
  src <- file.path(ROOT, "prompts", "spotfire-r-expression-function.md")
  lines <- readLines(src, encoding = "UTF-8", warn = FALSE)

  # 파일은 (소개) --- (AI 에게 주는 지침) --- (확인 방법) 세 덩어리다
  sep <- which(trimws(lines) == "---")
  if (length(sep) < 2) stop("지침 파일의 '---' 구분선이 2개가 아닙니다.")

  intro <- lines[2:(sep[1] - 1)]                       # 첫 줄(제목)은 버린다
  guide <- lines[(sep[1] + 1):(sep[2] - 1)]
  tail_ <- lines[(sep[2] + 1):length(lines)]

  paste0(
    "---\ntitle: 4. 지침 파일 붙여 쓰기\nparent: AI 활용법\nnav_order: 4\n---\n\n",
    "# 4. 지침 파일 붙여 쓰기\n\n",
    paste(intro, collapse = "\n"), "\n\n",
    "[지침 파일 원본 보기](", REPO, "/blob/main/prompts/spotfire-r-expression-function.md)",
    " · [원문 그대로 내려받기](", REPO,
    "/raw/main/prompts/spotfire-r-expression-function.md)\n\n",
    "## 붙여 넣을 본문\n\n",
    "아래 블록 전체를 복사해 AI 에게 주세요.\n\n",
    "````text\n", paste(guide, collapse = "\n"), "\n````\n\n",
    paste(tail_, collapse = "\n"), "\n"
  )
}

main <- function() {
  dir.create(OUT, showWarnings = FALSE, recursive = TRUE)
  for (f in list.files(OUT, pattern = "\\.md$", full.names = TRUE)) file.remove(f)

  examples <- load_examples()
  for (i in seq_along(examples)) {
    ex <- examples[[i]]
    writeLines(render_page(ex, i), file.path(OUT, paste0(gsub("_", "-", ex$slug), ".md")),
               useBytes = TRUE)
  }
  writeLines(render_index(examples), file.path(OUT, "index.md"), useBytes = TRUE)
  cat(sprintf("생성 완료: 예제 페이지 %d개 + 목차 -> %s\n", length(examples), OUT))

  writeLines(render_guide(), file.path(DOCS_DIR, "prompting", "04-guide-file.md"),
             useBytes = TRUE)
  cat("생성 완료: 지침 파일 페이지 -> docs/prompting/04-guide-file.md\n")
}

main()
