library(tidyverse)

busco_raw <- read_lines("results/busco/busco_raw_summary.txt")

busco_df <- busco_raw %>%
  separate(busco_raw, into = c("path", "metrics"), sep = ":C:") %>%
  mutate(
    genome = basename(dirname(path)),
    metrics = paste0("C:", metrics)
  ) %>%
  extract(metrics,
          into = c("C","S","D","F","M","n"),
          regex = "C:(.*)%\\[S:(.*)%,D:(.*)%\\],F:(.*)%,M:(.*)%,n:(.*)",
          convert = TRUE) %>%
  select(genome, C, S, D, F, M)

write_tsv(busco_df, "results/busco/busco_summary.tsv")