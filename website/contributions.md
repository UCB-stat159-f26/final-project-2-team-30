---
title: Team Contributions
---

The team's consolidated author contributions and personal reflections are also available in the [original Quarto document](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/author_contributions_reflections.qmd).

## Author Contributions

### Karen Liu Yau

- Worked on Part A — Temporal Patterns
- Developed the overall project website structure
- Configured GitHub Pages deployment
- Integrated all four parts' analyses, figures, and findings into the website
- Developed the website's research analysis pages, project overview, introduction, and conclusion
- Added website badges
- Tested and validated the website build and deployment
- Integrated website reproduction into `make all`

### Zhixin Xie

- Worked on Part B — Geographic Distribution
- Developed the root `README.md` for the entire project
- Compiled all four members' AI Documentation, Author Contributions, and Personal Reflections
- Cleaned up redundant files after project integration
- Reviewed the final project reproducibility
- Checked project requirements, identified issues

### Siyu Lin

- Worked on Part C — Incident Categories
- Developed the analysis notebooks for Parts A–D on the project website
- Created the website's Exploratory Data Analysis (EDA) notebook
- Updated the root `README.md` to reflect the completed website structure and setup instructions
- Completed the final website build and execution validation
- Coordinated fixes with teammates

### Peishan Zhou

- Worked on Part D — Year-to-Year Stability
- Integrated all four members' contributions into the Final Report (`report.qmd`)
- Unified the root `Makefile` for the entire project
- Consolidated the Conda environment configuration (`environment.yml`)
- Organized project licensing and documentation
- Addressed Binder compatibility issues
- Integrated and verified the overall project reproduction workflow

All four team members have reviewed and approved the author contribution statements above.

## Personal Reflections

### Karen Liu Yau
Through this final project, I learned that reproducible research involves much more than writing code and creating visualizations. Before this project, I mainly focused on whether my code worked and whether I could obtain the results I needed. However, I now understand that organizing files, documenting methods, testing functions, and making sure other people can reproduce the results are equally important.

For my individual section, I learned how to work with real-world police datasets and how different data cleaning decisions can affect the results. I also learned that calls for service and police stops represent different types of police activity, so it is important to be careful when comparing them and interpreting the findings.

One of the biggest challenges for me was setting up the entire group website. Since each group member worked on a different research topic, everyone had different code, datasets, figures, and ways of presenting their results. I had to understand not only my own analysis but also my group members' work to organize everything into one consistent website. I reviewed their code and documentation instead of simply copying their results because I wanted to make sure that the information presented on the website was accurate.

This process also helped me become more comfortable with Git, GitHub, branch management, file organization, and website development. I learned the importance of making meaningful commits throughout the project instead of committing everything at the end. Although setting up the website required a lot of additional time and effort, it helped me understand how individual research components can be combined into a complete and reproducible group project.

I also used AI as a learning and troubleshooting tool throughout the project. Instead of simply accepting its suggestions, I tried to understand the code, verify the information, and check whether the results matched our actual datasets and research questions.

Overall, this project helped me improve both my technical and collaboration skills. I am still not completely confident in my coding abilities, but I feel more comfortable working with larger projects, identifying problems, and finding solutions independently. The most important thing I learned is that good research is not only about obtaining results but also about making the entire research process transparent, understandable, and reproducible for others.

### Zhixin Xie
One of the biggest challenges in this project was realizing that my original data filtering method was not accurate enough. At first, I used 2024 because it was a complete year in the dataset, and the cleaned data could also be shared with my teammate. I had already finished the 2024 analysis, including data cleaning, calculations, and figures. However, when I reviewed my results, I noticed that the graphs included more ZIP codes than I expected for Berkeley. I looked up some of these ZIP codes and found that they were commonly associated with neighboring cities. This made me realize that filtering the data by the recorded city alone did not necessarily mean that every location was within Berkeley.

I decided to redo the geographic analysis instead of keeping the original results. Since I needed to clean the data, recalculate the summaries, and recreate the figures anyway, I started questioning why I was still using 2024. I realized that 2025 was also a complete year, while 2026 was incomplete. Therefore, I decided to use 2025, the most recent complete year. Although this meant repeating a large amount of work, I felt that it was important to correct the filtering method and improve the analysis rather than simply finish the project with the original results.

Another challenge was that calls and police stops used different geographic information. Calls had recorded ZIP codes, while stops had coordinates that could be checked against the Berkeley city boundary and assigned to Census ZCTAs. I also found some inconsistent ZIP codes in the Calls data. Instead of immediately removing these records, I used sensitivity analysis to check whether excluding them would change my conclusions. This taught me to investigate unexpected results and explain data limitations before making decisions.

I also learned more about automated testing and reproducibility. At first, I mainly focused on whether my code could run and produce the figures. Later, I wrote tests using synthetic data and created a Makefile and Conda environment to reproduce the full analysis. These steps helped me understand why getting a result once is not enough. I need to make sure the code works correctly and that other people can reproduce the results.

Finally, working with a teammate helped me improve my Git skills and understand the importance of collaboration. We worked on different branches and cleaned different datasets, but we both needed each other's data. Overall, this project taught me that data analysis is not only about writing code and making figures. It is also about questioning the results, finding mistakes, and being willing to redo the work when something is wrong.

### Siyu Lin
For Part C, I developed three research questions about call-category composition and arrest charges. I began by identifying the three ZIP areas with the most calls, but realized that total counts alone could not explain how these areas differed. I therefore compared their category percentages with the overall analysis sample. My second question examined whether these areas remained prominent after excluding Traffic Stop, the most common category. This helped me investigate whether their rankings depended heavily on one category. I also learned that an area’s share could increase after exclusion even though its record count decreased, because the denominator changed.

My third question explored common charges and differences across arrest types. Initially, I planned to show only the most frequent charges, but this would overlook multiple charges within records and unequal sample sizes. I expanded the analysis into five visualizations: the ten most frequent charges, charge composition across arrest types, proportions of records with one, two, or three or more charges, a boxplot with individual observations showing charge-count distributions, and sample sizes by arrest type. Together, these figures provided complementary perspectives on frequency, composition, variation, and the evidence supporting each comparison. I learned that deeper analysis can come from examining a question carefully from several angles rather than adding a complicated model.

Data preparation required more judgment than I initially expected. I checked actual date ranges rather than relying on filenames, examined missing values and duplicate records, and defined eligibility separately for each question. Missing dates did not necessarily require exclusion from analyses unrelated to time, while missing ZIP codes or categories prevented certain geographic comparisons. For Arrests, I separated multiple charge descriptions, trimmed whitespace, removed empty entries, and counted each distinct charge once per arrest record. This taught me to track changes in the observation unit: after splitting charges, a row represented a charge within a record rather than a separate arrest. Because the datasets covered different periods, I also avoided treating their counts as directly comparable.

Revising the visualizations helped me understand how presentation choices affect interpretation. I used within-area percentages to compare category composition across ZIP areas with different total counts. Selecting the same ten categories for every area made comparisons consistent, while grouping the remainder as Other improved readability but concealed detail. For arrest charges, horizontal bars accommodated long labels, and distribution plots revealed information that averages alone could hide. Showing sample sizes helped qualify percentage comparisons across arrest types. These adjustments reminded me that recorded calls are not population-adjusted risk measures, charges are not convictions, and visible differences do not establish their causes.

The project also strengthened my understanding of reproducibility. Organizing calculations into independent functions made their inputs, denominators, and outputs clearer, while small synthetic datasets and base R assertions helped me check expected counts, percentages, rankings, and charge deduplication. Makefile automation exposed outdated paths and dependencies that manual execution could overlook. Working between DataHub and my computer taught me about Conda environments, software versions, and the differences between Terminal, the R Console, and Quarto execution. I also learned that Quarto documents must run without relying on objects left in an interactive session, and that the website should connect detailed analysis pages with a main narrative that discusses saved results.

Finally, collaboration showed me why workflow conventions should be agreed upon early. Reorganizing directories required coordinated changes to scripts, tests, documentation, and the Makefile. Git branches, descriptive commits, and pull requests helped organize these changes, while resolving the .gitignore conflict taught me to preserve relevant contributions from both branches. If I repeated the project, I would propose a shared directory structure, environment strategy, and execution convention before substantial coding, then integrate small working changes into main regularly. I would also separate data preparation, analysis, report writing, and website organization earlier. My main lesson was that reliable research depends on making the entire path from source data to interpretation understandable and reproducible.

Developing the Analysis Notebooks for our group website further strengthened my understanding of reproducibility and research communication. I integrated the original R code from all four team members into five executable Markdown notebooks, including EDA and Parts A–D. I learned how to configure MyST, Jupyter kernels, Binder, and the computational environment, as well as how to use CSS and JavaScript to improve website presentation. Through multiple rounds of building, debugging, and reviewing the website, I realized that a reproducible research website should not simply display code and final results, but should clearly demonstrate how the results are generated. I also learned to balance computational transparency with readability by reducing redundant explanations, limiting table previews, and separating detailed research interpretations from executable notebooks.

### Peishan Zhou
While working on Part D, one of the biggest challenges for me was deciding how to clean the Calls for Service data. At first, I thought filtering records by City and NonBerkeley_Address would be enough to identify Berkeley calls. However, my teammate later noticed that some ZIP codes in our results were commonly associated with neighboring cities. This made me question whether our filtering decisions were completely reliable. I realized that even when the code runs successfully and the results look reasonable, there may still be problems with the underlying data.

Instead of immediately removing those ZIP codes to make our results look more consistent with Berkeley's geographic boundaries, I decided to investigate the issue further. We conducted additional sensitivity checks by excluding selected ZIP codes and comparing the results with our original analysis. Although the main findings in D1 and D2 remained unchanged, I understood that this did not necessarily mean every geographic assignment was correct. This experience taught me that data cleaning involves making judgments, and those decisions should be clearly explained rather than hidden.

Another important thing I learned was the value of reproducibility. By organizing reusable R functions, automated tests, a Conda environment, and a Makefile, I was able to reproduce the analysis from the original data. In future projects, I would like to investigate potential data inconsistencies earlier instead of only checking whether my final results are correct. I also learned that discussing unexpected findings with teammates can reveal problems that I might not notice when working on my own.
