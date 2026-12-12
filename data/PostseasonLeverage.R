
# Gerekli paketler
install.packages(c("dplyr", "ggplot2", "clubSandwich"))

library(dplyr)
library(ggplot2)
library(clubSandwich)

data <- read.csv("postseason_leverage_analysis.csv")

# İlk kontroller
head(data)
str(data)
dim(data)
summary(data)

# Sayısal değişkenler
numeric_columns <- c(
  "player_id",
  "season",
  "overall_pa",
  "overall_wrc_plus",
  "ll_pa",
  "ll_wrc_plus",
  "hl_pa",
  "hl_wrc_plus",
  "ll_hl_difference",
  "postseason_pa",
  "postseason_wrc_plus"
)

# Sayısal formata dönüştür
data[numeric_columns] <- lapply(
  data[numeric_columns],
  function(x) as.numeric(as.character(x))
)

# Sezon aralığı
data <- data %>%
  filter(season >= 2015, season <= 2026)

# Postseason PA şartı
data <- data %>%
  filter(postseason_pa > 0)

# Tekrarlanan oyuncu-sezon kontrolü
duplicates <- data %>%
  count(player_id, season) %>%
  filter(n > 1)

print(duplicates)

# LL-HL farkını yeniden hesapla
data <- data %>%
  mutate(
    ll_hl_difference = ll_wrc_plus - hl_wrc_plus
  )

# Analiz için gerekli değişkenleri bulunan kayıtlar
analysis_data <- data %>%
  filter(
    !is.na(ll_wrc_plus),
    !is.na(hl_wrc_plus),
    !is.na(overall_wrc_plus),
    !is.na(postseason_wrc_plus)
  ) %>%
  mutate(
    performance_group = ifelse(
      ll_hl_difference > 0,
      "LL > HL",
      "LL <= HL"
    )
  )

# Son kontroller
dim(analysis_data)
head(analysis_data)
table(analysis_data$performance_group)


# Genel istatistikler
analysis_data %>%
  summarise(
    oyuncu_sezon_sayisi = n(),
    ortalama_ll = mean(ll_wrc_plus),
    ortalama_hl = mean(hl_wrc_plus),
    ortalama_genel = mean(overall_wrc_plus),
    ortalama_postseason = mean(postseason_wrc_plus),
    ortalama_fark = mean(ll_hl_difference),
    medyan_postseason = median(postseason_wrc_plus)
  )

# Gruplara göre karşılaştırma
group_summary <- analysis_data %>%
  group_by(performance_group) %>%
  summarise(
    gozlem = n(),
    ortalama_ll = mean(ll_wrc_plus),
    ortalama_hl = mean(hl_wrc_plus),
    ortalama_fark = mean(ll_hl_difference),
    ortalama_postseason = mean(postseason_wrc_plus),
    medyan_postseason = median(postseason_wrc_plus),
    sd_postseason = sd(postseason_wrc_plus),
    .groups = "drop"
  )

print(group_summary)

welch_test <- t.test(
  postseason_wrc_plus ~ performance_group,
  data = analysis_data,
  var.equal = FALSE
)

print(welch_test)

mann_whitney <- wilcox.test(
  postseason_wrc_plus ~ performance_group,
  data = analysis_data,
  exact = FALSE
)

print(mann_whitney)


install.packages("effectsize")
library(effectsize)

effect_result <- hedges_g(
  postseason_wrc_plus ~ performance_group,
  data = analysis_data
)

print(effect_result)

# Pearson korelasyonu
correlation_pearson <- cor.test(
  analysis_data$ll_hl_difference,
  analysis_data$postseason_wrc_plus,
  method = "pearson"
)

print(correlation_pearson)

# Spearman korelasyonu
correlation_spearman <- cor.test(
  analysis_data$ll_hl_difference,
  analysis_data$postseason_wrc_plus,
  method = "spearman",
  exact = FALSE
)

print(correlation_spearman)

# Model 1
model1 <- lm(
  postseason_wrc_plus ~ ll_hl_difference,
  data = analysis_data
)

# Model 2
model2 <- lm(
  postseason_wrc_plus ~ overall_wrc_plus,
  data = analysis_data
)

# Model 3
model3 <- lm(
  postseason_wrc_plus ~ ll_hl_difference + overall_wrc_plus,
  data = analysis_data
)

summary(model1)
summary(model2)
summary(model3)

# Modellerin R-kare değerleri
model_comparison <- data.frame(
  Model = c("Model 1", "Model 2", "Model 3"),
  R_squared = c(
    summary(model1)$r.squared,
    summary(model2)$r.squared,
    summary(model3)$r.squared
  ),
  Adjusted_R_squared = c(
    summary(model1)$adj.r.squared,
    summary(model2)$adj.r.squared,
    summary(model3)$adj.r.squared
  )
)

print(model_comparison)


# Oyuncu bazında kümelenmiş standart hatalar
cluster_model3 <- coef_test(
  model3,
  vcov = "CR2",
  cluster = analysis_data$player_id,
  test = "Satterthwaite"
)

print(cluster_model3)

# LL-HL farkı ve postseason wRC+
ggplot(
  analysis_data,
  aes(
    x = ll_hl_difference,
    y = postseason_wrc_plus
  )
) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = "LL-HL Difference vs Postseason wRC+",
    x = "LL wRC+ - HL wRC+",
    y = "Postseason wRC+"
  ) +
  theme_minimal()

# Gruplara göre postseason wRC+
ggplot(
  analysis_data,
  aes(
    x = performance_group,
    y = postseason_wrc_plus
  )
) +
  geom_boxplot() +
  labs(
    title = "Postseason wRC+ by Performance Group",
    x = "Performance Group",
    y = "Postseason wRC+"
  ) +
  theme_minimal()


# Temizlenmiş analiz verisi
write.csv(
  analysis_data,
  "analysis_data.csv",
  row.names = FALSE
)

# Grup karşılaştırması
write.csv(
  group_summary,
  "group_summary.csv",
  row.names = FALSE
)

# Model karşılaştırması
write.csv(
  model_comparison,
  "model_comparison.csv",
  row.names = FALSE
)

# Etki büyüklüğü
write.csv(
  effect_result,
  "effect_result.csv",
  row.names = FALSE
)

# Model 3 kümelenmiş standart hata sonuçları
write.csv(
  as.data.frame(cluster_model3),
  "clustered_regression_results.csv",
  row.names = FALSE
)