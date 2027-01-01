"""Upload only original, authorized PNG assets using Roblox Open Cloud."""
import json
import os
import pathlib
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

ROOT = pathlib.Path(__file__).resolve().parents[1]
ART = ROOT / "assets" / "original"
MANIFEST = ROOT / "assets" / "asset_ids.json"
KEY = os.environ["ROBLOX_API_KEY"]
CREATOR = os.environ["ROBLOX_CREATOR_ID"]
if not CREATOR.isdigit():
    raise SystemExit("ROBLOX_CREATOR_ID deve ser o ID numerico do usuario.")
headers = {"x-api-key": KEY}
ids = json.loads(MANIFEST.read_text(encoding="utf-8"))
files = sorted(ART.glob("*.png"))
if not files:
    print("Nenhum PNG original para publicar. Nada a fazer.")
    raise SystemExit(0)

def api(method, url, data=None, content_type=None):
    h = dict(headers)
    if content_type:
        h["Content-Type"] = content_type
    req = urllib.request.Request(url, data=data, headers=h, method=method)
    try:
        with urllib.request.urlopen(req, timeout=90) as response:
            return json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Roblox HTTP {e.code}: {body[:1500]}") from e

for file in files:
    name = file.stem
    if name in ids:
        print(f"Ignorando {name}: ID ja registrado.")
        continue
    if file.stat().st_size > 20 * 1024 * 1024:
        raise RuntimeError(f"{file.name}: arquivo acima do limite de seguranca de 20 MB")
    boundary = "acl-" + uuid.uuid4().hex
    meta = json.dumps({"assetType": "Image", "displayName": name[:50], "description": "Original artwork for Anime Card Legends", "creationContext": {"creator": {"userId": CREATOR}}}).encode()
    png = file.read_bytes()
    parts = []
    for field, filename, content_type, content in [
        ("request", None, "application/json", meta),
        ("fileContent", file.name, "image/png", png),
    ]:
        disposition = f'Content-Disposition: form-data; name="{field}"'
        if filename:
            disposition += f'; filename="{filename}"'
        parts.append((f"--{boundary}\r\n{disposition}\r\nContent-Type: {content_type}\r\n\r\n").encode() + content + b"\r\n")
    body = b"".join(parts) + f"--{boundary}--\r\n".encode()
    result = api("POST", "https://apis.roblox.com/assets/v1/assets", body, f"multipart/form-data; boundary={boundary}")
    operation = result.get("operationId") or result.get("path") or result.get("name")
    if not operation:
        raise RuntimeError(f"Resposta sem operacao para {name}: {result}")
    operation = str(operation).removeprefix("operations/")
    for attempt in range(45):
        status = api("GET", f"https://apis.roblox.com/assets/v1/operations/{urllib.parse.quote(operation, safe='')}")
        if status.get("done"):
            if status.get("error"):
                raise RuntimeError(f"Roblox rejeitou {name}: {status['error']}")
            response = status.get("response", {})
            asset_id = response.get("assetId") or response.get("asset", {}).get("assetId")
            if not asset_id:
                raise RuntimeError(f"Operacao concluida sem assetId: {status}")
            ids[name] = str(asset_id)
            MANIFEST.write_text(json.dumps(ids, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")
            print(f"Publicado {name}: {asset_id}")
            break
        time.sleep(4)
    else:
        raise TimeoutError(f"Upload de {name} ainda nao concluiu; verifique Creator Dashboard.")
