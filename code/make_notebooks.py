#!/usr/bin/env python3
"""Generate one Quarto notebook per module from the lesson episodes.

    python3 code/make_notebooks.py            # run from the lesson root

Episodes may be .md or .Rmd; chunks with eval=FALSE stay unevaluated and
include=FALSE chunks (rendering setup) are left out.
Writes notebooks/module-<N>.qmd (exercise chunks left empty) and
notebooks/module-<N>-solutions.qmd (solutions included). Episode order comes
from config.yaml; an episode belongs to module N if its file name starts
with "m<N>-".  Prose, headings and R code are kept; learning-objective boxes,
instructor notes and figures are dropped.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODULES = {
    "1": "Module 1: Foundations",
    "2": "Module 2: Sequencing-based platforms (Visium, Visium HD)",
    "3": "Module 3: Imaging-based platforms (Xenium)",
    "4": "Module 4: Spatial statistics and multi-sample analysis",
}
DROP = {"questions", "objectives", "keypoints", "instructor", "prereq"}
DIV = re.compile(r"^:{3,}\s*([A-Za-z]+)?\s*$")
# R chunk fence: ```r (Markdown) or ```{r, opts} (R Markdown)
RCHUNK = re.compile(r"^```(?:r|\{r\b(.*)\})$")


def episode_order():
    eps, on = [], False
    for line in (ROOT / "config.yaml").read_text().splitlines():
        if line.startswith("episodes:"):
            on = True
            continue
        if on:
            if line.startswith("- "):
                eps.append(line[2:].strip())
            elif line and not line.startswith("#"):
                break
    return eps


def convert(path, solutions):
    text = path.read_text()
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    title = re.search(r"title:\s*'?(.*?)'?\s*$", m.group(1), re.M).group(1)
    body = text[m.end():]
    out = [f"## {title}", ""]
    stack = []           # open fenced-div classes
    in_code = False
    in_figure = False
    pending_opt = False
    skip_chunk = False   # include=FALSE chunks (rendering setup) are dropped
    for line in body.splitlines():
        # code fences
        if line.startswith("```"):
            if not in_code:
                in_code = True
                rchunk = RCHUNK.match(line.strip())
                skip_chunk = bool(rchunk) and bool(
                    re.search(r"include\s*=\s*FALSE", rchunk.group(1) or ""))
                show = not hidden(stack, solutions) and not skip_chunk
                fence = "```{r}" if rchunk else line
                pending_opt = bool(rchunk)
                if show:
                    out.append(fence)
                    # knitr chunk options (Rmd) -> Quarto cell options
                    if rchunk and re.search(r"eval\s*=\s*FALSE", rchunk.group(1) or ""):
                        out.append("#| eval: false")
                        pending_opt = False
            else:
                in_code = False
                if not hidden(stack, solutions) and not skip_chunk:
                    out.append("```")
            continue
        if in_code:
            if not hidden(stack, solutions) and not skip_chunk:
                if pending_opt and line.startswith("# NOT RUN"):
                    out.append("#| eval: false")
                out.append(line)
            pending_opt = False
            continue
        # fenced divs
        d = DIV.match(line)
        if d:
            cls = d.group(1)
            if cls:
                stack.append(cls)
                if cls == "solution" and solutions and not hidden(stack[:-1], solutions):
                    out += ["", "**Solution**", ""]
            else:
                closed = stack.pop() if stack else None
                if closed == "challenge" and not hidden(stack, solutions) and not solutions:
                    out += ["", "```{r}", "# YOUR TURN", "", "```", ""]
            continue
        if hidden(stack, solutions):
            continue
        if line.startswith("!["):           # figures, possibly over several lines
            in_figure = True
        if in_figure:
            in_figure = line.strip() != ""
            continue
        if re.match(r"^\[[^\]]+\]:\s", line):  # reference-style link targets
            out.append(line)
            continue
        if line.startswith("## "):
            line = "#" + line                # demote: episode title is ##
        out.append(line)
    txt = "\n".join(out).rstrip() + "\n"
    return re.sub(r"\n{3,}", "\n\n", txt)


def hidden(stack, solutions):
    for cls in stack:
        if cls in DROP:
            return True
        if cls == "solution" and not solutions:
            return True
    return False


def main():
    eps = episode_order()
    nbdir = ROOT / "notebooks"
    nbdir.mkdir(exist_ok=True)
    for n, mtitle in MODULES.items():
        files = [e for e in eps if e.startswith(f"m{n}-")]
        if not files:
            continue
        for sol in (False, True):
            head = [
                "---",
                f'title: "{mtitle}{" (solutions)" if sol else ""}"',
                "format: html",
                "editor_options:",
                "  chunk_output_type: inline",
                "---",
                "",
                "Run chunks one at a time (Ctrl/Cmd + Enter, or the green arrow).",
                "Every episode's **Setup** chunk loads a checkpoint, so you can start at any episode.",
                "",
            ]
            parts = [convert(ROOT / "episodes" / f, sol) for f in files]
            name = f"module-{n}{'-solutions' if sol else ''}.qmd"
            (nbdir / name).write_text("\n".join(head) + "\n\n".join(parts))
            print("wrote", nbdir / name)


if __name__ == "__main__":
    sys.exit(main())
