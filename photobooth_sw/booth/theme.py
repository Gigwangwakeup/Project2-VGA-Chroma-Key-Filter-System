"""UI 테마: 색, 폰트, 그리기 헬퍼.

모든 화면은 1280x720 고정 캔버스에 그린 뒤 창 크기에 맞춰 확대한다.
"""
import math
from functools import lru_cache
from pathlib import Path

import pygame

FONT_DIR = Path(__file__).resolve().parent.parent / "assets" / "fonts"
CANVAS = (1280, 720)

# ---- 색 ----
PAPER = (244, 241, 234)      # 배경 (따뜻한 종이색)
PAPER_DOT = (228, 223, 212)  # 배경 도트
CARD = (255, 255, 255)
INK = (22, 22, 24)           # 본문 글자
SUB = (128, 124, 118)        # 보조 글자
LINE = (214, 209, 199)
ACCENT = (255, 79, 154)      # 포인트 핑크
LIVE_RED = (235, 64, 52)
SHADOW = (0, 0, 0, 38)

FONT_FILES = {
    "pixel": "Galmuri11.ttf",
    "pixel_bold": "Galmuri11-Bold.ttf",
    "regular": "Pretendard-Regular.otf",
    "semibold": "Pretendard-SemiBold.otf",
    "bold": "Pretendard-Bold.otf",
}


@lru_cache(maxsize=64)
def font(kind, size):
    path = FONT_DIR / FONT_FILES[kind]
    if path.exists():
        return pygame.font.Font(str(path), size)
    return pygame.font.SysFont("malgungothic", size, bold="bold" in kind)


def text(surf, kind, size, s, color, **pos):
    img = font(kind, size).render(s, True, color)
    rect = img.get_rect(**pos)
    surf.blit(img, rect)
    return rect


def card(surf, rect, color=CARD, radius=18, shadow=True):
    rect = pygame.Rect(rect)
    if shadow:
        sh = pygame.Surface((rect.w + 24, rect.h + 24), pygame.SRCALPHA)
        for i, a in enumerate((10, 14, 18)):
            pygame.draw.rect(sh, (0, 0, 0, a), (12 - 4 + i * 2, 12 + i * 2, rect.w + 8 - i * 4, rect.h + 4 - i * 2),
                             border_radius=radius + 6 - i * 2)
        surf.blit(sh, (rect.x - 12, rect.y - 6))
    pygame.draw.rect(surf, color, rect, border_radius=radius)
    return rect


def keycap(surf, x, y, label, action, dark=False, size=22):
    """[ KEY ] 동작  형태의 키 안내. 오른쪽 끝 x 좌표 반환."""
    f = font("semibold", size - 4)
    lab = f.render(label, True, CARD if dark else INK)
    w = max(lab.get_width() + 22, 40)
    h = size + 14
    r = pygame.Rect(x, y, w, h)
    pygame.draw.rect(surf, INK if dark else CARD, r, border_radius=8)
    if not dark:
        pygame.draw.rect(surf, LINE, r, 2, border_radius=8)
        pygame.draw.line(surf, LINE, (r.x + 6, r.bottom - 2), (r.right - 6, r.bottom - 2), 3)
    surf.blit(lab, lab.get_rect(center=r.center))
    t = font("regular", size).render(action, True, INK)
    surf.blit(t, t.get_rect(midleft=(r.right + 10, r.centery)))
    return r.right + 10 + t.get_width()


def pill(surf, center, label, sub=None, color=INK, fg=CARD, pad=(44, 20), scale=1.0):
    f = font("bold", 30)
    img = f.render(label, True, fg)
    w = int((img.get_width() + pad[0] * 2) * scale)
    h = int((img.get_height() + pad[1] * 2) * scale)
    r = pygame.Rect(0, 0, w, h)
    r.center = center
    pygame.draw.rect(surf, color, r, border_radius=h // 2)
    surf.blit(img, img.get_rect(center=r.center))
    if sub:
        text(surf, "regular", 18, sub, SUB, midtop=(r.centerx, r.bottom + 12))
    return r


def ring(surf, center, radius, width, progress, color, bg=None):
    """안티에일리어싱 원형 진행 링 (2배로 그려서 축소)."""
    s = 2
    size = (radius + width) * 2 * s
    layer = pygame.Surface((size, size), pygame.SRCALPHA)
    c = size // 2
    R, W = radius * s, width * s
    if bg:
        pygame.draw.circle(layer, bg, (c, c), R, W)
    if progress > 0:
        steps = max(2, int(120 * progress))
        pts_out, pts_in = [], []
        for i in range(steps + 1):
            a = -math.pi / 2 + 2 * math.pi * progress * i / steps
            pts_out.append((c + R * math.cos(a), c + R * math.sin(a)))
            pts_in.append((c + (R - W) * math.cos(a), c + (R - W) * math.sin(a)))
        pygame.draw.polygon(layer, color, pts_out + pts_in[::-1])
    layer = pygame.transform.smoothscale(layer, (size // s, size // s))
    surf.blit(layer, layer.get_rect(center=center))


@lru_cache(maxsize=1)
def paper_background():
    bg = pygame.Surface(CANVAS)
    bg.fill(PAPER)
    for y in range(12, CANVAS[1], 24):
        for x in range(12, CANVAS[0], 24):
            bg.fill(PAPER_DOT, (x, y, 2, 2))
    return bg


def steps_bar(surf, current):
    """상단 진행 단계: 1 촬영 · 2 프레임 · 3 저장."""
    names = ["촬영", "프레임 선택", "저장"]
    x = CANVAS[0] - 40
    # 오른쪽 정렬로 뒤에서부터 배치
    for i, n in reversed(list(enumerate(names))):
        active = i == current
        done = i < current
        color = INK if (active or done) else SUB
        lab = font("semibold" if active else "regular", 18).render(n, True, color)
        x -= lab.get_width()
        surf.blit(lab, (x, 30))
        cx = x - 18
        if active:
            pygame.draw.circle(surf, ACCENT, (cx, 41), 13)
            text(surf, "bold", 15, str(i + 1), CARD, center=(cx, 41))
        elif done:
            pygame.draw.circle(surf, INK, (cx, 41), 13)
            text(surf, "bold", 15, str(i + 1), CARD, center=(cx, 41))
        else:
            pygame.draw.circle(surf, LINE, (cx, 41), 13, 2)
            text(surf, "bold", 15, str(i + 1), SUB, center=(cx, 41))
        x = cx - 13 - 14
        if i > 0:
            pygame.draw.line(surf, LINE, (x - 22, 41), (x - 2, 41), 2)
            x -= 36


def logo(surf, x=40, y=26):
    r = text(surf, "pixel_bold", 26, "FPGA", INK, topleft=(x, y))
    text(surf, "pixel_bold", 26, "4CUT", ACCENT, topleft=(r.right + 8, y))
