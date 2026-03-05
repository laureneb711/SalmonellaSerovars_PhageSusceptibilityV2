# ================================
# BUSCO QC Visualization Script
# ================================

library(tidyverse)

# ----------------
# Load Data
# ----------------

busco <- read_tsv("results/busco/busco_summary.tsv")

name_map <- read_tsv("results/genome_name_map.tsv")

# Merge organism names
qc <- busco %>%
  left_join(name_map, by = "genome")

# Shorten long organism names (optional but recommended)
qc <- qc %>%
  mutate(
    organism = str_replace(organism, "Salmonella enterica", "S. enterica")
  )


qc <- qc %>%
  mutate(
    quality_flag = case_when(
      C >= 98 ~ "High",
      C >= 95 ~ "Moderate",
      TRUE ~ "Low"
    )
  )
# ----------------
# 1️⃣ BUSCO Completeness Plot
# ----------------

ggplot(qc, aes(x = reorder(organism, C), y = C, fill = quality_flag)) +
  geom_col() +
  coord_flip() +
  labs(
    title = "BUSCO Completeness by Genome",
    x = "Genome",
    y = "Complete BUSCO (%)",
    fill = "Quality"
  ) +
  theme_minimal(base_size = 12)

# ----------------
# 2️⃣ Stacked BUSCO Categories
# ----------------

qc_long <- qc %>%
  select(organism, C, S, D, F, M) %>%
  pivot_longer(
    cols = c(S, D, F, M),
    names_to = "Category",
    values_to = "Percent"
  )

ggplot(qc_long, aes(x = reorder(organism, C), y = Percent, fill = Category)) +
  geom_col() +
  coord_flip() +
  labs(
    title = "BUSCO Category Breakdown",
    x = "Genome",
    y = "Percent"
  ) +
  theme_minimal(base_size = 12)

# ----------------
# 3️⃣ Completeness vs Missing
# ----------------

ggplot(qc, aes(x = C, y = M)) +
  geom_point(size = 3) +
  labs(
    title = "Complete vs Missing BUSCO",
    x = "Complete (%)",
    y = "Missing (%)"
  ) +
  theme_minimal(base_size = 12)

qc %>%
  arrange(-C) %>%
  select(organism, C, M)


table(qc$quality_flag)


#######
qc %>%
  filter(C < 95) %>%
  select(organism, C, M, D, F)

qc_high <- qc %>%
  filter(C >= 95)


####Looks like Heidi, KY, Javiana, and Elon are all missing a signfificant amount, and, therefore, should probably be left out of future analyses

# Filter high-quality genomes
qc_filtered <- qc %>%
  filter(C >= 95)

# Write genome IDs to file
write_tsv(
  qc_filtered %>% select(genome),
  "results/high_quality_genomes.tsv"
)
