# 기간 분리 DID 함수 (부록 E, F에서 사용)
# 직후: 2011-03-11 ~ 2011-06-30 / 이후: 2011-07-01 ~
ex_controls <- "ln_area + floor + age + age_sq + trend + trend_sq + trend_cu"
ex_fe_district <- "district + contract_month + contract_year"

ex_periods <- function(data) {
  data |>
    mutate(
      early_p = as.integer(contract_date >= event_date &
                             contract_date <= as.Date("2011-06-30")),
      late_p = as.integer(contract_date >= as.Date("2011-07-01"))
    )
}

ex_fit <- function(data, base, report, label,
                   fe = ex_fe_district, controls = ex_controls,
                   cl = ~ apt_id) {
  fml <- as.formula(paste0(
    "ln_price ~ ", paste(c(base, report), collapse = " + "),
    if (nzchar(controls)) paste0(" + ", controls) else "",
    " | ", fe
  ))
  m <- feols(fml, data = data, vcov = cl)

  ct <- coeftable(m)
  miss <- setdiff(report, rownames(ct))
  if (length(miss) > 0) stop("추정되지 않은 항: ", paste(miss, collapse = ", "))
  ci <- confint(m, parm = report, level = 0.95)

  tab <- data.frame(
    model = label,
    term = report,
    effect_pct = 100 * expm1(unname(ct[report, 1])),
    lower_95_pct = 100 * expm1(unname(ci[report, 1])),
    upper_95_pct = 100 * expm1(unname(ci[report, 2])),
    p_value = unname(ct[report, 4]),
    N = nobs(m),
    row.names = NULL
  )
  cat("\n====", label, "====\n")
  cat("관측치:", nobs(m), "/ 자동 제외:", paste(m$collin.var, collapse = ", "), "\n")
  list(model = m, table = tab)
}

ex_print <- function(tab) {
  print(
    tab |>
      mutate(across(c(effect_pct, lower_95_pct, upper_95_pct), ~ round(.x, 2)),
             p_value = round(p_value, 4)),
    row.names = FALSE
  )
}

# 두 계수 차이 검정 (Wald, 같은 모형)
ex_diff <- function(m, a, b) {
  V <- vcov(m); bh <- coef(m)
  d <- bh[a] - bh[b]
  se <- sqrt(V[a, a] + V[b, b] - 2 * V[a, b])
  data.frame(test = paste(a, "=", b),
             p_value = round(unname(2 * pnorm(-abs(d / se))), 4))
}
