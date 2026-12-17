library(qiime2R)
library(Biostrings)
library(dplyr)
library(writexl)

setwd("~/Escritorio/R/2026_COPROFAGIA/coprofagia")

repseq_r1_path <- "rep-seqs-dada2.qza"
seqs_r1 <- qiime2R::read_qza(repseq_r1_path)$data

r1_len_df <- as.data.frame(table(Retained_Length_bp = width(seqs_r1)), stringsAsFactors = FALSE) %>%
  rename(Primary_R1_ASV_Count = Freq) %>%
  mutate(
    Retained_Length_bp = as.numeric(Retained_Length_bp),
    Primary_R1_Percent = round(100 * Primary_R1_ASV_Count / sum(Primary_R1_ASV_Count), 2)
  ) %>%
  arrange(Retained_Length_bp)

print(r1_len_df)
summary(width(seqs_r1))