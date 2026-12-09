# AI Documentation

Tool: ChatGPT, OpenAI, GPT-6 and GPT-6.2  
Accessed: December 2026

## How I used AI

I used ChatGPT as a learning and coding assistant while completing my part of Project 3, Section A: Temporal Patterns. My part of the project focused on analyzing weekday and weekend patterns and comparing the hourly concentration of calls for service and police stops in Berkeley between 2024 and 2025. I mainly used ChatGPT when I had questions about the project requirements, needed help understanding statistical methods, encountered coding errors, or wanted to check my work.

1. At the beginning of the project, I asked ChatGPT for help understanding the project instructions and organizing my work. Since this was a group project, I wanted to make sure that my files followed the same folder structure as my group members so that we could merge our branches more easily later. I also discussed my research questions with ChatGPT to make sure they were reasonable and could be answered using the available datasets.

2. While working with the raw datasets, I asked ChatGPT questions about data cleaning and how to handle different date and time formats. The calls for service and police stops datasets had different structures, so I wanted to understand how to process them consistently. I also asked questions about missing values, repeated stop identifiers, time zone conversion, and how to correctly classify weekdays and weekends. I ran the R scripts myself and checked the cleaned datasets and summary results.

3. For my first research question (A1), I asked ChatGPT to explain how to make a fair comparison between weekdays and weekends since there are different numbers of weekdays and weekend days in each year. I wanted to understand why using average event counts instead of total event counts was more appropriate for this comparison. I also shared my code and results to check whether my calculations and interpretations were correct.

4. For my second research question (A2), I asked ChatGPT questions about hourly proportions and the Herfindahl-Hirschman Index (HHI). I wanted to understand how HHI measures concentration, what its minimum and maximum values mean, and how to interpret the differences between 2024 and 2025. I also asked for help checking whether my conclusions were supported by the numerical results.

5. I used ChatGPT to help me review my visualizations and Quarto reports. I wanted to make sure that the titles, labels, legends, tables, and figure descriptions were clear and consistent. I also asked ChatGPT to review my written explanations and identify anything that was unclear or missing.

6. While writing automated tests, I asked ChatGPT for suggestions about different situations that I should test. These included missing dates, invalid hours, repeated identifiers, incorrect proportions, and situations where multiple hours had the same peak percentage. I also asked for explanations about how to use `stopifnot()` and check whether a function correctly produced an error. I ran the tests myself to verify that the functions worked as expected.

7. I asked ChatGPT for help understanding how to set up a reproducible Conda environment and organize my Makefile. I wanted to make sure that another person could reproduce my analysis, figures, and reports without manually running every R script. When I encountered problems with the software environment or terminal commands, I shared screenshots and asked ChatGPT to explain what went wrong and how I could fix it.

8. Throughout the project, I used ChatGPT to review my README, repository structure, and Git commands. I wanted to make sure that my documentation explained the research questions, data sources, methods, findings, assumptions, limitations, and reproduction instructions. I also asked ChatGPT to check whether my changes were ready to commit and push to GitHub. I used separate commits for different parts of my work to keep my commit history organized.

Example prompts included:

- "Guide me to finish this project 3."
- "Check if this is correct for me."
- "Check both A1 and A2 outcomes"
- "Guidde me to fix these changes."

## Human Verification

I reviewed the explanations and suggestions from ChatGPT before using them in my project. I worked on my R scripts, automated tests, visualizations, Quarto reports, Makefile, and documentation in JupyterLab. When I had questions or encountered errors, I asked ChatGPT for guidance, reviewed the suggestions, and ran the code again to check whether the problems were resolved.

I checked the original datasets and cleaned datasets to verify the number of records, missing values, unique identifiers, and calendar coverage. After cleaning, my analysis included 121,253 calls for service and 8,752 unique police stops from 2024 and 2025.

I ran the automated tests for all seven temporal analysis functions, and all seven test groups passed successfully. I also checked that the hourly proportions added up to one for each year and event type.

To verify reproducibility, I activated my Conda environment and ran the complete Makefile from the repository root. The workflow successfully completed data validation, data cleaning, automated testing, both research question analyses, figure generation, and the rendering of both Quarto reports. The terminal returned an exit status of zero.

I also reviewed my Git status and commit history to make sure that my files were committed and pushed to my `Temporal-Patterns` branch.

ChatGPT helped me understand unfamiliar concepts, troubleshoot problems, and identify areas where I could improve my work. I reviewed its suggestions and checked the results myself. I take responsibility for the final code, statistical calculations, interpretations, figures, reports, and documentation for my part of the project.

## Data Protection

The datasets used in this project came from the publicly available Berkeley Police Department Transparency Hub. I mainly shared my R code, project instructions, terminal outputs, screenshots, summary statistics, and documentation when asking ChatGPT for help. I did not intentionally provide confidential research data or other protected research information.