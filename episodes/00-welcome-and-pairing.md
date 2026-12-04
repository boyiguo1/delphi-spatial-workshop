---
title: 'Welcome and Pairing'
teaching: 5
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- How will we work together today?
- What do the driver and navigator do?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Meet your partner and agree on who drives first.
- Confirm that your pair has a working RStudio session with the workshop data.

::::::::::::::::::::::::::::::::::::::::::::::::

## Working in pairs

Today you work in **pairs**, using one RStudio session per pair. Pair
programming is a good way to learn a new analysis. One person concentrates on
typing. The other has room to think about *what* the code does and *why*.

| Role | What you do |
|---|---|
| **Driver** | Types the code into the shared RStudio session. Says out loud what they are typing. |
| **Navigator** | Reads the next step in the lesson, catches typos, asks "why?", and raises the **red** sticky note when the pair is stuck. |

- **The less-experienced partner drives first.** Typing is how you learn the
  code.
- **Swap roles at every module boundary**, so each of you drives for two
  modules.
- **Use the session of the partner who has a working CHPC account.** Swap seats
  to change drivers. Never share passwords.

:::::::::::::::::::::::::::::::::::::::::: callout

## Sticky notes

- **Green**: "We finished the challenge" or "We're fine."
- **Red**: "We need help." Keep working on what you can while you wait.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Introduce yourselves (7 min)

Take turns telling your partner:

1. Your name and your lab or group.
2. What spatial data you work with, or plan to generate (platform, tissue).
3. One thing you want to be able to do by the end of today.

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2: Check your session (3 min)

The driver runs this in the RStudio console. When it prints the dimensions,
raise the **green** sticky note.

```r
library(SpatialExperiment)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))
dim(spe)
```

:::::::::::::::: solution

You should see `33538 4992`: about 33,500 genes measured in 4,992 Visium
spots. If you get an error instead, raise the red sticky note now so it gets
fixed before the first lecture.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Driver types, navigator thinks ahead; swap at each module.
- Green sticky = done, red sticky = stuck.
- Every episode starts from a checkpoint in `WS_DATA`, so you can always catch up.

::::::::::::::::::::::::::::::::::::::::::::::::
