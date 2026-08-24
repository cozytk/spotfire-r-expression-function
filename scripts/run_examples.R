# 예제 스크립트를 Spotfire 가 실행하는 방식과 똑같은 절차로 돌려 봅니다.
#
#   Rscript scripts/run_examples.R        전체 실행
#   Rscript scripts/run_examples.R 07     7번만 실행
#
# Spotfire 표현식 함수의 실행 절차
#   1) 표현식에 넘긴 컬럼을 input1, input2 ... 라는 변수로 만들어 준다
#   2) [스크립트] 칸의 코드를 실행한다
#   3) output 변수를 회수해 컬럼(또는 집계값)으로 되돌린다
#   - 집계 함수(kind: aggregation)는 2~3 을 '그룹마다 한 번씩' 반복한다
#
# 그래서 이 실행기는 계산 결과뿐 아니라 Spotfire 가 거부하는 출력까지 함께 점검합니다.
#   길이 불일치 / 스칼라가 아님 / factor / list / 반환 타입 불일치

source(file.path(dirname(sub("^--file=", "",
  grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1])), "common.R"))

GREEN <- "\033[32m"; RED <- "\033[31m"; YELLOW <- "\033[33m"; DIM <- "\033[2m"; OFF <- "\033[0m"

fail <- function(...) stop(paste0(...), call. = FALSE)

check_output <- function(out, expected_len, returns, kind) {
  notes <- character(0)

  if (is.data.frame(out)) {
    if (ncol(out) != 1) fail("data.frame 을 반환했는데 열이 ", ncol(out), "개입니다. 1열이어야 합니다.")
    notes <- c(notes, "1열 data.frame 반환 — 벡터로 반환하는 편이 단순합니다")
    out <- out[[1]]
  }
  if (is.list(out)) fail("list 를 반환했습니다. Spotfire 컬럼으로 변환할 수 없습니다.")
  if (is.factor(out)) {
    # 문서상 Spotfire 는 factor 를 String 으로 변환하지만, 라벨/코드 혼동을 막으려면 명시가 낫다
    notes <- c(notes, "factor 를 반환했습니다 — as.character() 로 명시하는 편이 안전합니다")
    out <- as.character(out)
  }

  if (kind == "aggregation") {
    if (length(out) != 1L) fail("집계 함수는 스칼라를 반환해야 하는데 길이가 ", length(out), " 입니다.")
  } else {
    if (length(out) != expected_len)
      fail("길이 계약 위반: 입력 ", expected_len, "행인데 출력이 ", length(out), "개입니다.")
  }

  checker <- TYPE_CHECK[[returns]]
  if (is.null(checker)) fail("알 수 없는 반환 타입: ", returns)
  if (!checker(out)) fail("반환 타입 ", returns, " 과 맞지 않습니다. 실제 R 타입: ", class(out)[1])

  if (all(is.na(out))) notes <- c(notes, "출력이 전부 NA 입니다 — 계산이 실제로 되었는지 확인하세요")
  list(value = out, notes = notes)
}

preview <- function(x, n = 5) {
  x <- head(x, n)
  if (inherits(x, "POSIXt")) x <- format(x, "%Y-%m-%d %H:%M:%S")
  if (is.numeric(x)) x <- ifelse(is.na(x), "NA", format(round(x, 4), trim = TRUE))
  paste(as.character(x), collapse = ", ")
}

run_one <- function(ex) {
  meta <- ex$meta
  kind <- if (is.null(meta$kind)) "column" else meta$kind
  df <- read_dataset(meta$data)

  missing <- setdiff(ex$args, names(df))
  if (length(missing)) fail("데이터에 없는 컬럼: ", paste(missing, collapse = ", "))

  expr <- parse(text = ex$code)

  bind <- function(rows) {
    env <- new.env(parent = globalenv())
    for (i in seq_along(ex$args)) assign(paste0("input", i), df[[ex$args[i]]][rows], envir = env)
    env
  }

  t0 <- Sys.time()
  if (kind == "aggregation") {
    grp <- meta$group
    if (is.null(grp)) fail("집계 함수 예제인데 group 메타데이터가 없습니다.")
    keys <- as.character(df[[grp]])
    idx <- split(seq_len(nrow(df)), keys)
    results <- character(0); values <- list()
    for (k in names(idx)) {
      env <- bind(idx[[k]])
      eval(expr, envir = env)
      if (!exists("output", envir = env, inherits = FALSE)) fail("output 변수를 만들지 않았습니다.")
      chk <- check_output(get("output", envir = env), length(idx[[k]]), meta$returns, kind)
      values[[k]] <- chk$value
    }
    elapsed <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    shown <- head(names(values), 4)
    detail <- paste(sprintf("%s=%s", shown, vapply(values[shown], preview, "", n = 1)), collapse = "  ")
    list(ok = TRUE, calls = length(idx), elapsed = elapsed,
         detail = sprintf("그룹 %d개 호출 · %s", length(idx), detail), notes = character(0))
  } else {
    env <- bind(seq_len(nrow(df)))
    eval(expr, envir = env)
    if (!exists("output", envir = env, inherits = FALSE)) fail("output 변수를 만들지 않았습니다.")
    chk <- check_output(get("output", envir = env), nrow(df), meta$returns, kind)
    elapsed <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    na_ratio <- mean(is.na(chk$value))
    list(ok = TRUE, calls = 1L, elapsed = elapsed,
         detail = sprintf("%d행 · NA %.1f%% · [%s ...]", length(chk$value), na_ratio * 100,
                          preview(chk$value)),
         notes = chk$notes)
  }
}

main <- function() {
  target <- commandArgs(trailingOnly = TRUE)
  examples <- load_examples()
  if (length(target)) {
    want <- sprintf("%02d", as.integer(target))
    examples <- Filter(function(e) sprintf("%02d", e$number) %in% want, examples)
    if (!length(examples)) stop("해당 번호의 예제가 없습니다.")
  }

  cat(sprintf("\nR %s · 예제 %d개 실행\n\n", getRversion(), length(examples)))
  failed <- character(0)
  for (ex in examples) {
    label <- sprintf("%02d %-34s", ex$number, substr(ex$meta$title, 1, 34))
    res <- tryCatch(run_one(ex), error = function(e) list(ok = FALSE, msg = conditionMessage(e)))
    if (isTRUE(res$ok)) {
      cat(sprintf("%s통과%s %s %s(%.0fms)%s\n", GREEN, OFF, label, DIM, res$elapsed * 1000, OFF))
      cat(sprintf("     %s%s%s\n", DIM, res$detail, OFF))
      for (n in res$notes) cat(sprintf("     %s참고: %s%s\n", YELLOW, n, OFF))
    } else {
      failed <- c(failed, ex$slug)
      cat(sprintf("%s실패%s %s\n     %s%s%s\n", RED, OFF, label, RED, res$msg, OFF))
    }
  }
  cat(sprintf("\n%s / %d 통과\n", length(examples) - length(failed), length(examples)))
  if (length(failed)) { cat("실패:", paste(failed, collapse = ", "), "\n"); quit(status = 1) }
}

main()
