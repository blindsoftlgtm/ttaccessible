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
