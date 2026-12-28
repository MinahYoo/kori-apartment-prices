# 후쿠시마 원전사고 이후 부산 아파트 실거래가의 단기 반응

2011년 후쿠시마 원전사고 뒤 고리원전에서 가까운 아파트의 가격이 먼 아파트보다 덜 올랐는지를 이중차분으로 분석했다. 부산 아파트 매매 실거래가를 사용했다.

유민아, 정승원, 김상욱, 신혜나 (2026년 11월)

## 결과

![월별 이중차분 추정치](figures/monthly_did_effects.png)

원전 20km 이내를 처치집단, 25km 이상을 통제집단으로 두고 사고 전후 1년의 거래 65,881건을 비교했다. 20~25km 구간은 뺐다.

| 기간 | 상대가격 효과 | 95% 신뢰구간 |
|---|---:|---:|
| 2011년 3월 11~31일 | -4.67% | [-8.84, -0.30] |
| 4월 | -2.98% | [-6.61, 0.79] |
| 5월 | -4.26% | [-8.09, -0.27] |
| 6월 | -6.43% | [-11.76, -0.77] |
| 사고 후 1년 평균 | -1.86% | [-5.34, 1.73] |

3월, 5월, 6월에는 하락이 5% 수준에서 유의했다. 7월부터는 유의한 달이 없었고 1년 평균도 유의하지 않았다. 효과는 통제집단과 비교한 값이며, 같은 기간 두 집단의 평균 거래가격은 모두 올랐다.

사고 후 경과일의 3차 다항식으로 추정하면 약 82일째에 -3.30%로 가장 낮고, 약 204일째에 0으로 돌아온다. 최저점의 양측 95% 신뢰구간은 0을 포함한다.

## 해석할 때 주의할 점

- 사고 전 월별 계수의 공동검정은 기각되지 않았다(p = 0.718). 하지만 2010년 12월과 2011년 1월 계수는 각각 유의했고, 분석기간을 전후 2년으로 늘리면 공동검정이 기각된다.
- Honest DiD에서 사전 변동의 0.25배만큼만 평행추세 위반을 허용해도 신뢰구간이 0을 포함한다.
- 통제집단 안에서 25~35km를 가짜 처치집단으로 둔 위약검정에서도 -2.56%가 유의하게 나왔다.
- 20~25km 구간을 통제집단에 넣으면 5% 수준에서 유의한 달이 없어진다.

그래서 이 결과를 원전사고의 인과효과로 확정하지는 않았다.

## 코드

| 파일 | 발제문 | 내용 |
|---|---|---|
| `analysis/01_price_by_distance.Rmd` | 그림 1 | 원전과의 거리별 가격 |
| `analysis/02_adjusted_price_trends.Rmd` | 그림 2 | 주택 특성을 조정한 두 집단의 가격 추이 |
| `analysis/03_event_study.Rmd` | 그림 3, 표 2 | 이벤트스터디와 사전추세 검정 |
| `analysis/04_monthly_did.Rmd` | 표 3 | 평균·월별 이중차분 |
| `analysis/05_dynamic_effect.Rmd` | 그림 4, 표 4 | 최대 하락과 회복 시점 |
| `analysis/06_volume_did.Rmd` | 표 5 | 거래량 |
| `analysis/07_built_before_2010.Rmd` | 표 8 | 2009년 이하 건축 아파트만 분석 |
| `analysis/08_no_buffer_zone.Rmd` | 표 9 | 20~25km를 통제집단에 포함 |
| `appendix/C_window_pretrend.Rmd` | 부록 C | 분석기간을 늘린 사전추세 검정 |
| `appendix/D_honest_did.Rmd` | 부록 D | Honest DiD, 처치집단 선형추세 |
| `appendix/E_extra_robustness.Rmd` | 부록 E | 거리 기준, 시간 통제, 고정효과 변경 |
| `appendix/F_placebo.Rmd` | 부록 F | 가짜 시점과 가짜 거리 |

`R/`에는 여러 파일이 함께 쓰는 함수가 있다. 표 6(거래 구성), 표 7(단지 고정효과의 월별 추정), 부록 B(기술통계) 코드는 저장소에 없다.

## 실행

1. 분석 자료를 `data/`에 둔다. 자료는 저장소에 없으며 만든 방법은 [data/README.md](data/README.md)에 적었다.
2. 패키지를 설치한다.

   ```r
   install.packages(c("readxl", "dplyr", "fixest", "ggplot2", "rmarkdown", "remotes"))
   remotes::install_github("asheshrambachan/HonestDiD")  # 부록 D
   ```

3. RStudio에서 Rmd를 열어 Knit하거나 저장소 폴더에서 다음을 실행한다.

   ```r
   rmarkdown::render("analysis/04_monthly_did.Rmd")
   ```

그림은 `figures/`, 표는 `outputs/`에 저장된다. 파일마다 따로 실행할 수 있다. 부록 D는 몇 분 걸리고 나머지는 1분 안에 끝난다. R 4.6.2, fixest 0.14.2, HonestDiD 0.2.8에서 실행했다.

## 참고한 연구

- 서미숙·조홍종 (2018). 원자력발전소의 잠재적 위험성이 국내 주택가격에 미치는 영향. 에너지경제연구 17(1).
- Tanaka, S., & Zabel, J. (2018). Valuing nuclear energy risk. *Journal of Environmental Economics and Management* 88.
- Rambachan, A., & Roth, J. (2023). A more credible approach to parallel trends. *Review of Economic Studies* 90(5).
