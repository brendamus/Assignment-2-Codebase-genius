# Codebase Genius: An Agentic Code-Documentation System

Codebase Genius is an AI-powered, multi-agent system designed to automatically generate high-quality documentation for any GitHub repository URL. It is built using the **Jaseci** platform, leveraging specialized Jac walkers for planning, mapping, analysis, and synthesis.

## System Architecture (Agents)

1.  **Code Genius (`main.jac`):** Orchestrates the process, handles the URL input, and manages the flow between agents.
2.  **Repo Mapper (`repomapper.jac`):** Clones the repository, generates a structured file-tree, and summarizes the project's README using an LLM.
3.  **Code Analyzer (`codeanalyzer.jac`):** Iteratively analyzes source files to construct a **Code Context Graph (CCG)** detailing functions, classes, and dependencies.
4.  **DocGenie (`docgenie.jac`):** Synthesizes the CCG and file-tree data into a final, human-readable Markdown document via an LLM.

## Setup and Execution

### 1. Prerequisites

Install dependencies:

```bash
pip install -r requirements.txt