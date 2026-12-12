---
title: Install and create extensions
description: Install TeamTalk Extensions, write a Python tool and publish a release.
keywords: extensions, ttx, SDK, Python, GitHub, Apple Intelligence
anchor: extensions
---

## Install an extension

In the TTAccessible application menu choose **Install Extension**.

- **From a File** opens a local .ttx package.
- **From a Link** downloads a package from a direct HTTPS address. For GitHub, use the release attachment link.
- **From a Source** starts with [TTAccessible Extensions](https://github.com/blindsoftlgtm/TTAccessible-Extensions). Choose Download or enter another public GitHub repository URL. Select a file and release tag, then choose Review. An empty list means there are no eligible published packages.

Check the actions before choosing Install. Replace Extension overwrites the installed package of the same name. Open the **Extensions** menu and choose the extension name to run a tool or remove the package. Server actions respect your account permissions. Apple Intelligence tools use text you enter on a compatible Mac with Apple Intelligence enabled on macOS 26 or later. Check generated text before sharing it.

## Create a tool in Python

This example turns your own notes into a checklist. Download [ttx.py](https://github.com/blindsoftlgtm/TTAccessible-Extensions/blob/main/ttx.py) using GitHub’s Download raw file button. Save the following as checklist.py beside it. Use Python 3.8 or later and run only source you trust.

```python
from ttx import Extension

tool = Extension("Checklist")
tool.intelligence("Create checklist", "Convert my notes into a checklist. Include only tasks explicitly mentioned. Keep deadlines unchanged.")
tool.build("Checklist.ttx")
```

In Terminal, run `python3 checklist.py` in that folder. Install Checklist.ttx from a file. Choose Extensions → Checklist → Create checklist, type your notes and choose Run on This Mac. TTAccessible reads the package without running Python.

## Publish through your own source

On your public repository’s Releases page, create a release with a version tag, attach Checklist.ttx and publish it as a regular release. Share the repository URL. Drafts, pre-releases, source archives and files committed to a branch do not appear in From a Source.
