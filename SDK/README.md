# TTAccessible Extensions

**To distribute an extension through From a Source, you must attach its .ttx file to a published release on your own public GitHub repository’s Releases page.** Committing files to a branch, creating a tag alone or saving a draft will not list an extension. TTAccessible ignores source archives and pre-releases.

## Publish your own source

1. Create a public GitHub repository for your extensions. You can host multiple extensions in one repository.
2. Build each extension with the Python SDK and test the resulting .ttx locally using TTAccessible → Install Extension → From a File in 2.0 beta 2.
3. In your repository open Releases and choose Draft a new release. Choose a version tag and describe the tools and their requirements.
4. Attach the built .ttx files as release assets. Leave the pre-release option off, then choose Publish release. Check that each file appears under Assets. For updates, publish a new release with the updated file.
5. Share your repository URL, for example https://github.com/blindsoftlgtm/TTAccessible-Extensions . Users choose TTAccessible → Install Extension → From a Source, paste the repository URL, select a file and tag, then review the actions. From a Link also accepts a direct HTTPS release asset link.

An empty list is expected until the first eligible release. The [Releases page](https://github.com/blindsoftlgtm/TTAccessible-Extensions/releases) is where published extensions appear.

## Python SDK

Download [ttx.py](ttx.py) and put it alongside your own Python script. Use Python 3.8 or later. Run only source you trust. The SDK builds data files. TTAccessible never runs the Python code. Packages allow 20 uniquely named tools, single-line names up to 64 UTF-8 bytes and single-line prompts up to 1024 bytes. Each package must fit within 64 KiB.

Use open_panel for accounts, bans, properties or recaps. Normal server permissions apply. Intelligence tools process text entered by the user on a compatible Mac with Apple Intelligence enabled on macOS 26 or later. They cannot read messages, access audio or post results automatically.

## Documentation examples

These are teaching examples only. Save either code block as example.py next to ttx.py and run `python3 example.py` to build a local practice file.

### Moderator Toolkit

```python
from pathlib import Path
from ttx import Extension

extension = Extension("Moderator Toolkit")
extension.open_panel("Review accounts", "accounts")
extension.open_panel("Review bans", "bans")
extension.open_panel("Inspect server", "properties")
extension.open_panel("Review discussion", "recaps")
extension.intelligence("Draft announcement",
                       "Turn the supplied notes into a short, clear channel announcement. Preserve dates and names. Do not invent details.")
extension.build(Path(__file__).with_name("Moderator.ttx"))
```

### Discussion Assistant

```python
from pathlib import Path
from ttx import Extension

tools = Extension("Discussion Assistant")
tools.open_panel("Open conversation history", "recaps")
tools.intelligence("List decisions", "Extract decisions and action items from the supplied text. Include owners only where stated.")
tools.intelligence("Plain language", "Rewrite the supplied text in plain language using short sentences. Keep technical names intact.")
tools.build(Path(__file__).with_name("Discussion.ttx"))
```

## Build a checklist tool

Save this as checklist.py beside ttx.py and run `python3 checklist.py`. Install Checklist.ttx from a file and enter notes to create a checklist on a compatible Mac.

```python
from ttx import Extension

tool = Extension("Checklist")
tool.intelligence("Create checklist", "Convert my notes into a checklist. Include only tasks explicitly mentioned. Keep deadlines unchanged.")
tool.build("Checklist.ttx")
```
