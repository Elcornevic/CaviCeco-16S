library(qiime2R)
library(Biostrings)
library(dplyr)
library(readxl)
library(writexl)

setwd("/home/victor/Escritorio/R/2026_COPROFAGIA/coprofagia")

s1_path <- "Supplementary Data S1. Preprocessing Sensitivity Analysis.xlsx"
repseq_r1_path <- "rep-seqs-dada2.qza"

seqs_r1 <- qiime2R::read_qza(repseq_r1_path)$data
len_vec <- Biostrings::width(seqs_r1)

r1_len_df <- as.data.frame(table(Retained_Length_bp = len_vec), stringsAsFactors = FALSE) %>%
  dplyr::rename(Primary_R1_ASV_Count = Freq) %>%
  dplyr::mutate(
    Retained_Length_bp = as.numeric(Retained_Length_bp),
    Primary_R1_Percent = round(100 * Primary_R1_ASV_Count / sum(Primary_R1_ASV_Count), 2)
  ) %>%
  dplyr::arrange(Retained_Length_bp)

length_comparison_df <- data.frame(
  Workflow = c("Primary_Untrimmed_R1", "Primer_Trimmed_R1_Cutadapt"),
  Truncation_Setting = c("--p-trunc-len 0; --p-trim-left 0; --p-trunc-q 2", "Primer trimmed with cutadapt; no fixed truncation length"),
  Retained_Length_bp = c(paste(unique(r1_len_df$Retained_Length_bp), collapse = ", "), "120"),
  Total_Representative_ASVs = c(sum(r1_len_df$Primary_R1_ASV_Count), 4432),
  Percent_At_Length = c("100.00%", "100.00%"),
  stringsAsFactors = FALSE
)

if (file.exists(s1_path)) {
  sheets_existing <- readxl::excel_sheets(s1_path)
  wb_list <- lapply(sheets_existing, function(sh) {
    readxl::read_excel(s1_path, sheet = sh)
  })
  names(wb_list) <- sheets_existing
  wb_list[["Primary_R1_Read_Lengths"]] <- r1_len_df
  wb_list[["Read_Length_Comparison"]] <- length_comparison_df
  writexl::write_xlsx(wb_list, path = s1_path)
} else {
  writexl::write_xlsx(
    list(
      "Primary_R1_Read_Lengths" = r1_len_df,
      "Read_Length_Comparison" = length_comparison_df
    ),
    path = s1_path
  )
}

print(r1_len_df)
print(length_comparison_df)