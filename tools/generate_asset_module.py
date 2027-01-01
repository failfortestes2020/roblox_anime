import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
ids = json.loads((root / "assets/asset_ids.json").read_text(encoding="utf-8"))
lines = ["-- Generated automatically from assets/asset_ids.json", "return {"]
for key, value in sorted(ids.items()):
    if not key.replace("_", "").isalnum() or not str(value).isdigit():
        raise ValueError(f"Invalid asset key or ID: {key}")
    lines.append(f'  ["{key}"] = "{value}",')
lines.append("}")
(root / "src/ReplicatedStorage/AssetIds.lua").write_text("\\n".join(lines) + "\\n", encoding="utf-8")
