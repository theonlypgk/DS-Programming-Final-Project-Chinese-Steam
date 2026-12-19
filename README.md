# Simplified Chinese support and reach on Steam

DATA2010 Data Science Programming, final project.

- **Question:** should a Steam game support Simplified Chinese, for which genres, and when?
- **Data:** two snapshots of the Steam catalogue (2024-01-11 and 2026-06-20; FronkonGames, 2024, 2026).
- **Approach:** reach = number of reviews. Both questions are answered in reviews per month. SQ1 compares games with and without Simplified Chinese; SQ2 compares games that added Simplified Chinese after launch with games that did not.

The notebook `scripts/steam_chinese_analysis.ipynb` has the same sections as this file.

**Contents**
- [I. Setup and how to reproduce](#i-setup-and-how-to-reproduce)
- [II. Data science life cycle](#ii-data-science-life-cycle)
  - [1. Business understanding](#1-business-understanding)
  - [2. Data collection](#2-data-collection)
  - [3. Data processing](#3-data-processing)
  - [4. Data analysis / EDA](#4-data-analysis--eda)
  - [5. Data modelling](#5-data-modelling)
  - [6. Model deployment](#6-model-deployment)
- [Limitations](#limitations)
- [Team and contributions](#team-and-contributions)
- [Use of AI tools](#use-of-ai-tools)
- [References](#references)

---

# I. Setup and how to reproduce

**Files**

```
scripts/steam_chinese_analysis.ipynb   all the code
requirements.txt                       exact package versions
data/README.md                         description of the dataset
data/raw/                              the two input files (Git LFS), never changed
outputs/tables/                        stage 3: output tables as csv (read back by stages 4-5)
outputs/eda/                           stage 4: EDA tables and figures
outputs/results/                       stage 5: result tables and figures
report/                                report, reflections, slides
_quarto.yml                            settings to build the report
```

- `data/` = input only; `outputs/` = everything the notebook writes → Run All writes it again.

**Needed (install once)**
- [Git](https://git-scm.com) with [Git LFS](https://git-lfs.com) (the Windows installer of Git already includes Git LFS)
- Python 3.12 or 3.13
- [VS Code](https://code.visualstudio.com) with the Python and Jupyter extensions
- [Quarto](https://quarto.org) to build the report
  - Windows: open PowerShell and run `winget install Posit.Quarto`
  - Mac: open Terminal and run `brew install --cask quarto` (needs [Homebrew](https://brew.sh))

**Steps**
1. Open a terminal (VS Code: *Terminal → New Terminal*).
2. Turn on Git LFS, once per computer: `git lfs install`
3. Download the project: `git clone https://github.com/theonlypgk/DS-Programming-Final-Project-Chinese-Steam.git`
4. Go into the project folder: `cd DS-Programming-Final-Project-Chinese-Steam`
5. Install the packages: `pip install -r requirements.txt`
6. In VS Code: *File → Open Folder* → choose `DS-Programming-Final-Project-Chinese-Steam`, then open `scripts/steam_chinese_analysis.ipynb`.
7. *Select Kernel* (top right) → choose the Python used in step 5.
8. Click *Run All*.
9. Build the report: in the terminal, in the project folder, run `quarto render`. The result is `report/report.pdf`.

Or, after step 5, run the whole notebook in one command: `jupyter nbconvert --to notebook --execute --inplace scripts/steam_chinese_analysis.ipynb`

**If something goes wrong**
- `data/raw/games_2026.csv` is only a few lines (not ~400 MB) → run `git lfs pull` in the project folder.
- `ModuleNotFoundError` → the kernel is not the Python of step 5 → choose it again (step 7).
- `quarto` is not recognized (Windows) or `command not found: quarto` (Mac) → Quarto is not installed, or the terminal was opened before it was installed → install it, then close and reopen VS Code.
- `Jupyter is not available in this Python installation` when building the report → Quarto uses another Python than the one of step 5 → install the packages there too: `py -m pip install -r requirements.txt` (Windows) or `python3 -m pip install -r requirements.txt` (Mac).
- Project already cloned before → get the latest version with `git pull`.

**How to read the notebook**
- The steps have the same numbers as in this file (for example 3.1.4 or 4.1.2).
- The comments above each block of code explain what the block does and why it is needed.

---

# II. Data science life cycle

## 1. Business understanding

Mandarin Chinese has more native speakers than any other language, about 990 million ([Ethnologue, 2025](https://de.statista.com/statistik/daten/studie/674488/umfrage/sprachen-weltweit-mit-den-meisten-muttersprachlern)). Simplified Chinese is also the second most used language on Steam: in the survey of November 2026, 21.90% of the surveyed users had Steam in Simplified Chinese vs 39.50% in English ([Valve, 2026](https://store.steampowered.com/hwsurvey/Steam-Hardware-Software-Survey-Welcome-to-Steam)). However, the problem is that for non-Chinese studios, reaching these players means translating the game, which costs money and time. We want to help a studio decide whether that cost is worth it.

**Main question:** should a Steam game support Simplified Chinese, for which genres, and when?

| | Question |
|---|---|
| SQ1 | How much larger is the reach of games with Simplified Chinese, and in which genres? |
| SQ2 | Does adding Simplified Chinese after launch still increase reach, and in which genres? |
| SQ3 | For each genre: translate at launch, later, or not a priority? |

**Reach** means how many players a game gets to. It is measured by the number of reviews (positive and negative), because Steam does not publish sales and only someone who has the game can review it, so a game with more players usually has more reviews. In leaked sales data of 11,445 Steam games, units sold and number of reviews had a correlation of over 90% (Kontus, 2021).

Only a small part of the players writes a review, so 8 reviews per month stand for many more than 8 new players. The number of reviews is therefore used to compare games with each other, and not to count their players.

## 2. Data collection

We use the Steam Games Dataset by FronkonGames (Hugging Face `FronkonGames/steam-games-dataset`, MIT license), which has one row per game. SQ2 wants to know how many % more reviews games get after adding Chinese, compared to games of the same genre that did not add it. So we need the languages and the number of reviews of every game at two dates, before (January 2024) and after (June 2026). Both are saved in `data/raw/`, because the online dataset keeps being updated and our results must stay the same on every run. Details are in [data/README.md](data/README.md).

| | 2024 snapshot | 2026 snapshot |
|---|---|---|
| File | `games_2024.csv` | `games_2026.csv` |
| Date | 2024-01-11 | 2026-06-20 |
| Commit | `aefdeb1ff1a739b92ac5338682cc2610a0328505` | `52ba62abfa707a2fa31f4d147c2777a9d9fbd2da` |
| Raw rows | 85,103 | 125,855 |
| Used for | SQ2 | SQ1, SQ2 |

