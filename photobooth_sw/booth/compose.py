"""4컷 세로 스트립 합성 + 저장."""
from datetime import datetime
from pathlib import Path

import numpy as np
import pygame

from booth.theme import font

# 프레임 테마: 미리보기 화면에서 ←/→ 로 선택
FRAME_THEMES = [
    {"name": "블랙", "bg": (18, 18, 20), "text": (245, 245, 245), "accent": (255, 79, 154)},
    {"name": "화이트", "bg": (250, 249, 245), "text": (22, 22, 24), "accent": (22, 22, 24)},
    {"name": "핑크", "bg": (255, 196, 218), "text": (70, 24, 48), "accent": (255, 255, 255)},
    {"name": "레트로 블루", "bg": (36, 64, 196), "text": (255, 255, 255), "accent": (255, 216, 77)},
    {"name": "민트", "bg": (176, 232, 214), "text": (20, 60, 52), "accent": (255, 255, 255)},
]


def array_to_surface(rgb):
    """(H, W, 3) RGB numpy -> pygame Surface."""
    return pygame.surfarray.make_surface(np.ascontiguousarray(rgb.swapaxes(0, 1)))


def scale_nearest(surf, factor):
    w, h = surf.get_size()
    return pygame.transform.scale(surf, (w * factor, h * factor))  # Nearest (레트로)


def make_strip(frames, cfg, theme, when=None):
    """frames: RGB numpy 배열 리스트 -> 세로 스트립 Surface."""
    s = cfg["strip"]
    scale, margin, gap, footer = s["scale"], s["margin"], s["gap"], s["footer"]
    cell_w = cfg["source"]["width"] * scale
    cell_h = cfg["source"]["height"] * scale
    n = len(frames)

    W = cell_w + margin * 2
    H = margin + n * cell_h + (n - 1) * gap + footer
    strip = pygame.Surface((W, H))
    strip.fill(theme["bg"])

    for i, f in enumerate(frames):
        strip.blit(scale_nearest(array_to_surface(f), scale), (margin, margin + i * (cell_h + gap)))

    # 하단: 로고 + 날짜 (픽셀 폰트)
    when = when or datetime.now()
    fy = margin + n * cell_h + (n - 1) * gap
    cx = W // 2
    title = font("pixel_bold", 64).render(s["title"], True, theme["text"])
    strip.blit(title, title.get_rect(midtop=(cx, fy + 30)))
    sub = font("pixel", 22).render(s["subtitle"], True, theme["accent"])
    strip.blit(sub, sub.get_rect(midtop=(cx, fy + 104)))
    date = font("pixel", 22).render(when.strftime("%Y.%m.%d %H:%M"), True, theme["text"])
    strip.blit(date, date.get_rect(midtop=(cx, fy + 136)))
    return strip


def save_session(frames, strip, out_root, when=None):
    """output/YYYYMMDD_HHMMSS/ 에 원본(160x120) 각 장 + 스트립 저장. 폴더 경로 반환."""
    when = when or datetime.now()
    folder = Path(out_root) / when.strftime("%Y%m%d_%H%M%S")
    folder.mkdir(parents=True, exist_ok=True)
    for i, f in enumerate(frames, 1):
        pygame.image.save(array_to_surface(f), str(folder / f"shot{i}.png"))
    pygame.image.save(strip, str(folder / "strip.png"))
    return folder
