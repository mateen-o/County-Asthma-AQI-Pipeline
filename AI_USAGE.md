# AI Usage

This file records how our team used generative AI on this project. Each team member keeps their own section up to date.

## Our approach

In our proposal we planned to use AI mainly to debug, explain errors, and help choose libraries. In practice we also used it to draft files and guide coding in SQL and Python, which we then ran, tested and checked on our own machines. Each entry below says exactly what the AI produced and what the team member did, so the split is clear.

---

## Abdulmateen Oyediran: Data pipeline, database schema, and validation

### 2026-11-17: Building the data pipeline from scratch

#### Tools used

- Claude (Anthropic), in the Claude app. Model: Claude Opus 5.5.
- GitHub Copilot in VS Code.

#### What I asked for

- Help writing and troubleshooting Python commands, pipeline scripts, and SQL for cleaning, merging, and validating the data.
- Explanations of Python errors and database connection problems.
- Guidance on whether to switch from PostgreSQL to SQLite.
- Suggestions for coding choices, script headers, and project documentation.

#### What the AI produced

- Feedback on data issues based on checks of the CDC and EPA websites:
  - The EPA annual county file lacked FIPS codes.
  - PLACES had no 2023 asthma estimates for Kentucky and Pennsylvania.
  - PLACES used Connecticut's new planning regions.
- Diagnoses of setup and coding errors, including:
  - A PostgreSQL authentication failure caused by a separate local PostgreSQL installation using port 5432.
  - A Python indentation error.
- Checks of my drafts of the following pipeline files:
  - `scripts/database_connection.py`
  - `scripts/download_raw_data.py`
  - `scripts/load_raw_data.py`
  - `scripts/profile_raw_tables.py`
  - `scripts/build_clean_tables.py`
  - `scripts/validating_database.py`
  - `run_pipeline.py`
  - `sql/01_create_raw_tables.sql`
  - `sql/02_create_clean_tables.sql`
  - `sql/03_create_analysis_table.sql`
- A summary of the data-profile results and options for handling Connecticut, counties with short monitoring years, and the selection of county-level health measures.
- Initial drafts of the pipeline section of `README.md` and of this file.
- Corrections to several lines of code and word choices in comments.
- Coding suggestions in VS Code and help drafting headers for my scripts.

#### What I did myself

- Built and assembled the working pipeline in my local project, creating the Python and SQL files and then giving them to Claude to check my work.
- Wrote and revised Python and SQL with AI guidance, rather than treating the generated drafts as finished deliverables.
- Ran every command and script on my own machine, worked through setup and execution problems, and reran the pipeline to check whether the changes resolved them.
- Managed the local development setup and made the final decision to switch from PostgreSQL to SQLite after encountering database setup and connection problems.
- Examined the data-profile results and made the final decisions about handling Connecticut, missing and suppressed asthma estimates, and counties with short monitoring years.
- Picked smoking, obesity, lack of health insurance, and physical inactivity as the additional county-level measures to include alongside asthma.
- Checked that the raw database tables contained the same number of rows as the downloaded source files and compared the EPA counts with EPA's published file list.
- Reviewed the cleaned county counts and the breakdown of available, unpublished, and suppressed asthma values to check that the outputs matched the data profile.
- Ran all 16 validation checks against the real data and confirmed that they passed.
- Wrote the original analysis-table comment that AI later helped correct.

#### Decisions I made

- Switched from PostgreSQL to SQLite after encountering setup problems, because a single database file would be easier for teammates to rebuild and could be accessed from both Python and R.
- Kept Connecticut in the dataset but marked it as "not comparable" rather than dropping it.
- Kept counties with short monitoring years and flagged those with fewer than 274 monitored days out of 365, using 75% coverage as the threshold.
- Included smoking, obesity, lack of health insurance, and physical inactivity as county-level measures alongside asthma.

#### How I checked it

- Confirmed that database row counts matched the downloaded files exactly:
  - PLACES: 229,298 rows.
  - EPA annual files: 993 and 1,004 rows.
  - EPA daily files: 325,707 and 324,751 rows.
- Compared the EPA row counts with EPA's published file list.
- Ran a data profile and confirmed that the cleaned counts matched its results:
  - 3,144 counties in total.
  - 2,956 counties with an asthma value.
  - 187 counties with no published asthma value in Kentucky and Pennsylvania.
  - One county with a suppressed asthma value.
- Ran all 16 validation checks against the real data; all passed.
- Fresh-copy rebuild test (cloning the repo to a new folder and running `python run_pipeline.py`): passed. It re-downloaded all five files, produced the same row counts as my original build, and passed 16 of 16 validation checks.

#### Files affected

- All files in `scripts/` and `sql/`
- `run_pipeline.py`
- `environment.yml`
- `.gitignore`
- `README.md`
- `AI_USAGE.md`

### 2026-12-13: Aligning the repository with the final report

#### Tools used

- Claude (Anthropic), in the Claude app. Model: Claude Opus 5.5.

#### What I asked for

- A review of the team's final report draft against the PUBH 6854 rubric.
- A check of this repository against what the report says.


## Ethan Dula: Statistical analysis (R)

### Tools and model

- ChatGPT (OpenAI): Model GPT-6.2
- Dates of use: Approximately December 1-14, 2026

### What I asked it

- Guidance on accessing the SQLite database in R and conducting statistical analyses.
- Assistance with reviewing R code, interpreting statistical results, and understanding methodological limitations.
- Feedback on the statistical analysis sections of the report and presentation.
- Guidance on reproducibility, package management, and project documentation.

### What the AI produced

- R code suggestions and explanations of statistical methods.
- Suggestions for interpreting and presenting statistical results.
- Feedback on the R analysis script, report, and presentation.
- Instructions for using renv and troubleshooting package-related errors.
- Helped revise the `README.md` and `AI_USAGE.md` documentation.

### What I did myself

- Built the database locally and developed and revised the R analysis script with AI guidance.
- Conducted all statistical analyses in RStudio on my own computer.
- Made final analytical decisions in coordination with the group.
- Prepared and finalized the statistical analysis sections of the report and presentation.
- Created the `renv.lock` file and manually uploaded the R files and updated the documentation on GitHub.

### How I checked it

- Reviewed the suggested R code and tested it locally.
- Verified sample sizes, missing values, descriptive statistics, and regression results.
- Checked whether the R output matched the statistical results presented in the report.
- Verified the required R packages and their versions.
- Conducted local reproducibility tests and requested additional testing from group members. Package loading in the isolated environment was limited by Windows security restrictions.

### Files affected
- `asthma_analysis.R`
- `renv.lock`
- `README.md`
- `AI_USAGE.md`

---

## Kathleen Lane: Visualizations

### 2026-12-1: Fixing a Choropleth Display Error

#### Tools used
I used Claude Sonnet 5.5.

#### What I asked for
While creating the code for my choropleth visuals, I ran into the following error:
```
ValueError                                Traceback (most recent call last)
Cell In[28], line 11
      7     color_continuous_scale="Viridis",
      8     title="U.S. State Map",
      9 )
     10 
---> 11 fig.show()

File ~/miniforge3/envs/asthma-air-quality/lib/python3.12/site-packages/plotly/basedatatypes.py:3420, in BaseFigure.show(self, *args, **kwargs)
   3387 """
   3388 Show a figure using either the default renderer(s) or the renderer(s)
   3389 specified by the renderer argument
   (...)   3416 None
   3417 """
   3418 import plotly.io as pio
-> 3420 return pio.show(self, *args, **kwargs)

File ~/miniforge3/envs/asthma-air-quality/lib/python3.12/site-packages/plotly/io/_renderers.py:415, in show(fig, renderer, validate, **kwargs)
    410     raise ValueError(
    411         "Mime type rendering requires ipython but it is not installed"
    412     )
    414 if not nbformat or Version(nbformat.__version__) < Version("4.2.0"):
--> 415     raise ValueError(
    416         "Mime type rendering requires nbformat>=4.2.0 but it is not installed"
    417     )
    419 display_jupyter_version_warnings()
    421 ipython_display.display(bundle, raw=True)

ValueError: Mime type rendering requires nbformat>=4.2.0 but it is not installed
```
I pasted this error into AI with the prompt, "Help me solve this error."

#### What the AI produced
This error just means the nbformat package is missing (or too old) in your asthma-air-quality environment. Plotly needs it to render figures inline in Jupyter/VS Code notebooks.

Fix: install it into that conda environment. In a terminal:
```
conda activate asthma-air-quality
conda install -c conda-forge "nbformat>=4.2.0"
```

#### What I did myself
I made sure the kernel in Visual Studio Code was set to the `asthma-air-quality` environment. Then I pasted the conda install code into the Visual Studio Code terminal and installed nbformat in the environment. I then ran into the same error when running all cells in my notebook again. I figured out I needed to restart the kernel before running all cells for the nbformat install to work.

### 2026-12-6: Editing Choropleth Display

#### Tools used
I used Claude Sonnet 5.5.

#### What I asked for
I was unable to find how to change the dimensions of the display or change the title of the legend in the choropleth function documentation. So, I gave Claude the following prompt: 

"How can I edit this code to change the dimensions of the visualizations and change the title of the legend?"
```
fig = px.choropleth(
    state_analysis_table,
    locations="state_abbreviation",          # Two-letter state abbreviations
    locationmode="USA-states", # Built-in U.S. state boundaries
    color="median_aqi",             # Column used to shade each state
    scope="usa",               # Zooms and frames the map to the U.S.
    color_continuous_scale="Viridis",
    title="Median AQI by State (2023)",
)

fig.show()
```
#### What the AI produced
AI suggested using the labels, width, and height arguments within the function:

```
labels={"median_aqi": "Median AQI"},
width=1000,
height=600
```

#### Follow Up
I realized that simply changing the dimensions was just making the white space around the choropleth image larger, rather than increasing the size of the map visual itself. I followed up, asking, "Is there a way to increase the size of the map within the figure? I think changing the figure size is only changing the surrounding white space."

#### What the AI produced
Claude gave me a few suggestions but I wanted to go with the simplest. I used the following advice:
```
The continental U.S. is roughly 1.6x wider than tall, so a figure near that ratio leaves little empty space. For example, width=1000, height=625. If your figure is much wider than that, the map is limited by height and you'll see extra space on the sides. If it's much taller, you'll see extra space above and below.
```
#### Follow Up
I then wanted to be able to put the Titles of the Maps in the Center of the Visualization, as the default is the left side of the visual. I asked, "How to put title in the middle of the visual?"

#### What the AI produced
AI gave me the following code, which I integrated into my code:
```
fig.update_layout(
    title=dict(
        text="Median AQI by State (2023)",
        x=0.5,
        xanchor="center",
    )
)
```

#### Final Follow Up
I wanted to add values to the state-level choropleths. I asked Claude, "How can I add text overlays for state labels?"

#### What the AI produced
I incorporated the following code into mine, changing the chosen text column to `average_asthma_age_adjusted_percent` for the asthma visual.
```
fig.add_trace(
    go.Scattergeo(
        locations=state_analysis_table["state_abbreviation"],
        locationmode="USA-states",
        text=state_analysis_table["median_aqi"].round(0).astype(int),
        mode="text",
        textfont=dict(size=9, color="white"),
        hoverinfo="skip",
        showlegend=False,
    )
)
```

#### Note
I did not end up using AI as much as I anticipated. Instead, I relied on reading various function documentation! 
