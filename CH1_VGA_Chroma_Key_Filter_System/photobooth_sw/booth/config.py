"""config.yaml 로드/저장."""
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
CONFIG_PATH = ROOT / "config.yaml"


def load_config(path=CONFIG_PATH):
    with open(path, "r", encoding="utf-8") as f:
        return yaml.safe_load(f)


def save_crop(crop, path=CONFIG_PATH):
    """config.yaml 의 capture.crop 한 줄만 교체 (주석 유지)."""
    lines = Path(path).read_text(encoding="utf-8").splitlines(keepends=True)
    value = "null" if crop is None else "[%d, %d, %d, %d]" % tuple(crop)
    for i, line in enumerate(lines):
        if line.lstrip().startswith("crop:"):
            indent = line[: len(line) - len(line.lstrip())]
            lines[i] = f"{indent}crop: {value}\n"
            break
    else:
        raise RuntimeError("config.yaml 에서 crop 항목을 찾지 못함")
    Path(path).write_text("".join(lines), encoding="utf-8")
