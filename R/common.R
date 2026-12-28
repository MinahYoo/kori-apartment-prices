# 공통 설정과 표본 구성 함수. analysis/와 appendix/의 Rmd가 첫머리에서 불러온다.
# Rmd를 knit하면 작업 폴더가 해당 Rmd 폴더이므로 경로는 한 단계 위를 기준으로 한다.

library(readxl)
library(dplyr)
library(fixest)

data_path <- "../data/아파트_실거래가_중복제거_수정.xlsx"
if (!file.exists(data_path)) {
  stop("data/ 폴더에 '아파트_실거래가_중복제거_수정.xlsx'가 없습니다. data/README.md를 확인하세요.")
}

figure_dir <- "../figures"
output_dir <- "../outputs"
dir.create(figure_dir, showWarnings = FALSE)
dir.create(output_dir, showWarnings = FALSE)

# 실거래가 자료를 읽고 중복 거래가 없는지 확인
read_trades <- function(path = data_path) {
  raw <- read_excel(path, sheet = "통합자료", range = cell_cols("A:T"))
  dup_key <- c(
    "address", "address_road", "apt_name",
    "contract_year", "contract_month", "contract_day",
    "exarea_m2", "floor", "price", "built_year"
  )
  stopifnot(!anyDuplicated(as.data.frame(raw[dup_key])))
  raw
}

busan <- c(
  "중구", "서구", "동구", "영도구", "부산진구", "동래구", "남구", "북구",
  "해운대구", "사하구", "금정구", "강서구", "연제구", "수영구", "사상구", "기장군"
)

event_date <- as.Date("2011-03-11")

# 기간 [start, end]의 부산 거래 (거리 제한 전)
# trend: trend_origin부터의 경과연수 (공통 3차 시간추세)
make_sample <- function(raw, start, end, trend_origin = start) {
  raw |>
    mutate(
      district = trimws(as.character(district)),
      apt_id = as.character(apt_id),
      contract_date = as.Date(sprintf(
        "%04d-%02d-%02d",
        as.integer(contract_year), as.integer(contract_month), as.integer(contract_day)
      )),
      year_month = format(contract_date, "%Y-%m"),
      # 2011년 3월 = 0, 2011년 2월 = -1
      event_month = 12L * (as.integer(contract_year) - 2011L) +
        (as.integer(contract_month) - 3L),
      post = as.integer(contract_date >= event_date),
      age = contract_year - built_year,
      trend = as.numeric(contract_date - trend_origin) / 365.25
    ) |>
    filter(
      district %in% busan,
      contract_date >= start, contract_date <= end,
      is.finite(dist_km), dist_km >= 0,
      !is.na(apt_id), apt_id != "",
      is.finite(price), price > 0,
      is.finite(exarea_m2), exarea_m2 > 0,
      is.finite(floor), is.finite(age), age >= 0, is.finite(trend)
    ) |>
    mutate(
      ln_price = log(price), ln_area = log(exarea_m2), age_sq = age^2,
      trend_sq = trend^2, trend_cu = trend^3
    )
}

# 처치 20km 이내 / 통제 25km 이상
keep_groups <- function(data) {
  data |>
    filter(dist_km <= 20 | dist_km >= 25) |>
    mutate(treat = as.integer(dist_km <= 20))
}
