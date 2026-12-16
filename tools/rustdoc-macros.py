"""Show public macros and imports alongside the rendered rustdoc inventory."""
import json
from pathlib import Path
import sys

tools, source, output = map(Path, sys.argv[1:])
sys.path.insert(0, str(tools))
from rustdoc_megadoc import document_macro

data = json.loads(source.read_text())
index, paths = data["index"], data["paths"]
root = index[str(data["root"])]
lines = [f"# Macros in {root['name']} {data['crate_version']}", ""]
for key in root["inner"]["module"]["items"]:
    item = index[str(key)]
    if item["visibility"] != "public":
        continue
    use = item["inner"].get("use")
    if item["inner"].keys() & {"macro", "proc_macro"}:
        lines.extend(document_macro(item, index, paths))
    elif use and paths.get(str(use["id"]), {}).get("kind") in {"macro", "proc_attribute", "proc_derive"}:
        lines.append(f"- `{use['name']}` from `{use['source']}`")
if len(lines) == 2:
    lines.append("No public macros or macro imports at the crate root.")
output.write_text("\n".join(lines) + "\n")
