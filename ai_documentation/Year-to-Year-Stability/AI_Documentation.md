# AI Documentation — Part D: Year-to-Year Stability

**AI Tool:** ChatGPT  
**Model:** GPT-6  
**Use During:** November–December 2026  
**Project:** STAT 159 Final Project — Part D: Year-to-Year Stability

I used ChatGPT to help understand the datasets, develop R scripts, troubleshoot errors, organize my analysis, and improve the reproducibility of my work.

## 1. Calls for Service Data Cleaning

I used ChatGPT when examining the raw Calls for Service dataset and deciding how to prepare it for analysis. One important issue was converting UTC timestamps to Berkeley local time before identifying the year of each record.

I also needed help understanding the `NonBerkeley_Address` variable. Some records were labeled as Berkeley addresses but had uncertain geographic assignments. We investigated these records before deciding how to handle them.

**Example prompts:**
- "How can I convert UTC timestamps to Berkeley local time in R before filtering the data by year?"
- "Why do some records have Berkeley as their city but also contain information in NonBerkeley_Address?"
- "How can I examine the records with uncertain ZIP codes before deciding whether to exclude them?"

ChatGPT helped me develop and review the cleaning script, including geographic filtering and record-count checks.

I verified the results by examining the records retained and excluded at each stage. The final cleaned Calls dataset contains 304,740 records from 2021 to 2025.

## 2. Police Stops Data and Team Collaboration

For D2, I needed to use the Police Stops dataset prepared by my teammate. ChatGPT helped me understand the structure of the cleaned Stops data. I also used ChatGPT to understand Git commands for accessing specific files from my teammate's branch without merging unrelated changes.

**Example prompts:**
- "How can I use the cleaned Police Stops dataset from my teammate's branch?"
- "What is the difference between ZIP codes and Census ZCTAs?"
- "How can I copy only one file from another Git branch without merging the entire branch?"

## 3. D2: Changes in Calls and Police Stops

I used ChatGPT to help compare the geographic distributions of Calls for Service and Police Stops between 2024 and 2025.

One challenge was that Calls use recorded ZIP codes, while Stops use Census ZCTAs. We discussed how to align the area codes for the comparison and handle areas without records.

**Example prompts:**
- "How can I compare changes in geographic shares when Calls and Stops have different total record counts?"
- "Should I use the union of ZIP and ZCTA area codes for D2?"

I checked that the geographic shares added up to 100% for each year and dataset. The analysis identified three areas with opposite-direction changes: 94702, 94705, and 94720.

## 4. Verification and Responsibility

ChatGPT provided explanations and suggested code. I used these suggestions while working in R, JupyterLab, Quarto, and GitHub.

I ran the scripts myself, inspected the printed results, checked geographic filtering decisions, compared cleaned datasets, and verified that the automated tests and Makefile workflow completed successfully.

The final data cleaning decisions, analyses, interpretations, and submitted work remain my responsibility.