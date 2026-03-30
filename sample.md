---
title: Sample Academic Paper with Markdown
author: Jane Doe
bibliography: references.bib
---

# Introduction

This is a sample document demonstrating the Markdown-to-PDF pipeline. It supports standard Markdown syntax and processes citations using the `--citeproc` engine.

# Formatting Features

You can use standard Markdown formatting:

- **Bold text** for emphasis.
- *Italic text* for titles or nuance.
- [External links](https://pandoc.org) to useful resources.

## New Paragraphs

Just leave a blank line between blocks of text to create a new paragraph. This is essential for readability in academic writing.

# Tables

| Method       | Precision | Recall | F1 Score |
|--------------|-----------|--------|----------|
| Baseline     | 0.72      | 0.68   | 0.70     |
| Our Approach | **0.89**  | **0.85** | **0.87** |
| Human Expert | 0.91      | 0.90   | 0.91     |

Table: Comparison of methods on the benchmark dataset.

# Images

To include an image, use the standard syntax:

<!-- ![A placeholder image](./path/to/image.png) -->

*(Note: Uncomment and provide a real path to include an image in your PDF.)*

# Bibliography and Citations

Citations are handled automatically. For example, we can cite a work by Knuth [@knuth1984] or a more recent study [@doe2023].

All cited works will appear in the "References" section below.

# References
