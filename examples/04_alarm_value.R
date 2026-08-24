# 알람 메시지 본문에서 계측값만 뽑아내기
#
#   input1 = 메시지 컬럼(String)
#   output = "대문자키=숫자" 패턴의 숫자. 패턴이 없는 메시지는 NA.

txt <- as.character(input1)

pos <- regexpr("[A-Z_]+=-?[0-9]+(\\.[0-9]+)?", txt)
hit <- regmatches(txt, pos)                 # 매칭된 원소만 돌아온다

output <- rep(NA_real_, length(txt))        # 길이를 먼저 확보하고
output[pos > 0] <- as.numeric(sub("^[A-Z_]+=", "", hit))   # 매칭된 자리만 채운다
