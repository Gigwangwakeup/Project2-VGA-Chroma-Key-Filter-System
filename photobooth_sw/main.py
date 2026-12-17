"""FPGA 4컷 포토부스 (MVP).

조작:
  SPACE  촬영 시작 / 완료 화면 넘기기
  ← →    (프레임 선택) 프레임 색 변경
  ENTER  (프레임 선택) 저장
  R      (프레임 선택) 다시 찍기
  ESC    진행 취소 → 대기화면 / 대기화면에서는 종료
  F11    전체화면 토글

실행:
  python main.py          # 캡처보드 사용
  python main.py --fake   # 하드웨어 없이 테스트 패턴으로 실행
"""
import argparse
import math
import sys

import pygame

from booth import theme as T
from booth.capture import Capture, FakeCapture
from booth.compose import FRAME_THEMES, array_to_surface, make_strip, save_session
from booth.config import ROOT, load_config

IDLE, COUNTDOWN, FLASH, REVIEW, SAVED = "IDLE", "COUNTDOWN", "FLASH", "REVIEW", "SAVED"


class Booth:
    def __init__(self, cfg, fake=False):
        self.cfg = cfg
        self.b = cfg["booth"]
        self.src_w = cfg["source"]["width"]
        self.src_h = cfg["source"]["height"]
        self.out_dir = ROOT / cfg.get("output_dir", "output")

        pygame.init()
        pygame.display.set_caption("FPGA 4CUT")
        self.win_size = (cfg["window"]["width"], cfg["window"]["height"])
        self.fullscreen = cfg["window"].get("fullscreen", False)
        self._set_mode()
        self.canvas = pygame.Surface(T.CANVAS)
        self.clock = pygame.time.Clock()

        self.cap = (FakeCapture(cfg) if fake else Capture(cfg)).start()

        self.state = IDLE
        self.t_state = 0
        self.shots = []
        self.theme_idx = cfg["strip"].get("default_theme", 0) % len(FRAME_THEMES)
        self.strip = None
        self.strip_preview = None
        self.saved_path = None
        self.message = ""

    # ---------- 공통 ----------
    def _set_mode(self):
        if self.fullscreen:
            self.screen = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)
        else:
            self.screen = pygame.display.set_mode(self.win_size, pygame.RESIZABLE)

    def _go(self, state):
        self.state = state
        self.t_state = pygame.time.get_ticks()

    def _elapsed(self):
        return pygame.time.get_ticks() - self.t_state

    def _now(self):
        return pygame.time.get_ticks()

    # ---------- 상태 전이 ----------
    def start_session(self):
        self.shots = []
        self.strip = None
        self.message = ""
        self._go(COUNTDOWN)

    def _compose(self):
        self.strip = make_strip(self.shots, self.cfg, FRAME_THEMES[self.theme_idx])
        sw, sh = self.strip.get_size()
        ph = 600
        self.strip_preview = pygame.transform.smoothscale(self.strip, (round(sw * ph / sh), ph))

    def update(self):
        e = self._elapsed()
        if self.state == COUNTDOWN:
            if e >= self.b["countdown_sec"] * 1000 + self.b["shot_delay_ms"]:
                frame = self.cap.get_frame()
                if frame is None:
                    self.message = "영상 신호가 없어요. 연결을 확인해주세요."
                    return  # 신호 돌아올 때까지 대기
                self.message = ""
                self.shots.append(frame)
                self._go(FLASH)
        elif self.state == FLASH:
            if e >= self.b["flash_ms"]:
                if len(self.shots) < self.b["shots"]:
                    self._go(COUNTDOWN)
                else:
                    self._compose()
                    self._go(REVIEW)
        elif self.state == SAVED:
            if e >= self.b["result_sec"] * 1000:
                self._go(IDLE)

    def save(self):
        try:
            self.saved_path = save_session(self.shots, self.strip, self.out_dir)
            print(f"[저장] {self.saved_path}")
            self.message = ""
            self._go(SAVED)
        except Exception as ex:  # 저장 실패해도 앱은 유지
            self.message = f"저장 실패: {ex}"
            print(f"[오류] 저장 실패: {ex}", file=sys.stderr)

    def on_key(self, key):
        if key == pygame.K_F11:
            self.fullscreen = not self.fullscreen
            self._set_mode()
            return True
        if key == pygame.K_ESCAPE:
            if self.state == IDLE:
                return False
            self.message = ""
            self._go(IDLE)
            return True
        if self.state == IDLE and key == pygame.K_SPACE:
            self.start_session()
        elif self.state == REVIEW:
            if key in (pygame.K_RETURN, pygame.K_KP_ENTER):
                self.save()
            elif key == pygame.K_r:
                self.start_session()
            elif key in (pygame.K_LEFT, pygame.K_RIGHT):
                d = 1 if key == pygame.K_RIGHT else -1
                self.theme_idx = (self.theme_idx + d) % len(FRAME_THEMES)
                self._compose()
        elif self.state == SAVED and key == pygame.K_SPACE:
            self._go(IDLE)
        return True

    # ---------- 그리기: 부품 ----------
    def _live(self, c, rect, show_live_badge=True):
        """라이브뷰를 rect 크기로 (정수배 Nearest) 그림."""
        frame = self.cap.get_frame()
        if frame is not None:
            c.blit(pygame.transform.scale(array_to_surface(frame), rect.size), rect)
            if show_live_badge:
                b = pygame.Rect(rect.x + 16, rect.y + 16, 78, 30)
                pygame.draw.rect(c, (0, 0, 0), b, border_radius=15)
                if (self._now() // 600) % 2 == 0:
                    pygame.draw.circle(c, T.LIVE_RED, (b.x + 18, b.centery), 6)
                T.text(c, "pixel_bold", 15, "LIVE", (255, 255, 255), midleft=(b.x + 32, b.centery))
        else:
            pygame.draw.rect(c, (34, 34, 38), rect)
            T.text(c, "pixel_bold", 40, "NO SIGNAL", (110, 110, 118), center=(rect.centerx, rect.centery - 14))
            T.text(c, "regular", 18, "캡처보드 연결을 기다리는 중...", (110, 110, 118),
                   center=(rect.centerx, rect.centery + 28))

    def _toast(self, c):
        if not self.message:
            return
        img = T.font("semibold", 20).render(self.message, True, (255, 255, 255))
        r = img.get_rect(center=(T.CANVAS[0] // 2, T.CANVAS[1] - 50)).inflate(48, 24)
        pygame.draw.rect(c, T.INK, r, border_radius=r.h // 2)
        c.blit(img, img.get_rect(center=r.center))

    def _strip_left(self, c):
        p = self.strip_preview
        r = p.get_rect(midtop=(300, 92))
        T.card(c, r.inflate(0, 0), color=FRAME_THEMES[self.theme_idx]["bg"], radius=4)
        c.blit(p, r)

    # ---------- 그리기: 화면 ----------
    def draw_idle(self, c):
        T.logo(c)
        # 왼쪽: 라이브뷰 카드 (x4 = 640x480)
        lr = pygame.Rect(72, 132, self.src_w * 4, self.src_h * 4)
        T.card(c, lr.inflate(24, 24))
        self._live(c, lr)

        # 오른쪽: 안내
        x = 780
        T.text(c, "pixel_bold", 18, "RETRO PHOTO BOOTH", T.ACCENT, topleft=(x, 176))
        T.text(c, "bold", 50, "오늘의 네 컷을", T.INK, topleft=(x, 210))
        T.text(c, "bold", 50, "픽셀로 남겨보세요", T.INK, topleft=(x, 272))
        T.text(c, "regular", 20, "화면을 보고 네 번 포즈를 취해주세요.", T.SUB, topleft=(x, 360))
        T.text(c, "regular", 20, f"한 컷마다 {self.b['countdown_sec']}초 카운트다운이 있어요.", T.SUB,
               topleft=(x, 390))

        pulse = 1.0 + 0.035 * math.sin(self._now() / 260)
        btn = T.pill(c, (x + 190, 500), "SPACE  촬영 시작", color=T.ACCENT, scale=pulse)
        T.text(c, "regular", 17, "스페이스바를 눌러 시작", T.SUB, midtop=(btn.centerx, btn.bottom + 14))

        nx = T.keycap(c, x, 650, "F11", "전체화면", size=18)
        T.keycap(c, nx + 24, 650, "ESC", "종료", size=18)

    def draw_shoot(self, c):
        T.logo(c)
        T.steps_bar(c, 0)
        # 라이브뷰 x5 = 800x600
        lr = pygame.Rect(60, 96, self.src_w * 5, self.src_h * 5)
        T.card(c, lr.inflate(16, 16), radius=12)
        self._live(c, lr)

        n_done = len(self.shots)
        cur = min(n_done + (0 if self.state == FLASH else 1), self.b["shots"])

        # 카운트다운 오버레이
        if self.state == COUNTDOWN:
            e = self._elapsed()
            total = self.b["countdown_sec"] * 1000
            remain = self.b["countdown_sec"] - e // 1000
            center = lr.center
            disk = pygame.Surface((260, 260), pygame.SRCALPHA)
            pygame.draw.circle(disk, (0, 0, 0, 110), (130, 130), 124)
            c.blit(disk, disk.get_rect(center=center))
            T.ring(c, center, 118, 10, min(1.0, e / total), T.ACCENT, bg=(255, 255, 255, 70))
            if remain > 0:
                t = (e % 1000) / 1000
                k = 1.0 + 0.35 * max(0.0, 1 - t * 5)  # 매 초 처음에 톡 튀어나옴
                img = T.font("pixel_bold", 130).render(str(remain), True, (255, 255, 255))
                img = pygame.transform.smoothscale(img, (int(img.get_width() * k), int(img.get_height() * k)))
                c.blit(img, img.get_rect(center=(center[0], center[1] + 6)))
            else:
                T.text(c, "pixel_bold", 44, "찰칵!", (255, 255, 255), center=center)

        # 오른쪽 패널
        x = 912
        T.text(c, "pixel_bold", 18, f"SHOT {cur} / {self.b['shots']}", T.ACCENT, topleft=(x, 112))
        T.text(c, "bold", 34, f"{cur}번째 컷", T.INK, topleft=(x, 140))
        T.text(c, "regular", 18, "화면을 보고 포즈를 취해주세요", T.SUB, topleft=(x, 190))

        tw, th = self.src_w, self.src_h
        for i in range(self.b["shots"]):
            r = pygame.Rect(x + (i % 2) * (tw + 12), 240 + (i // 2) * (th + 12), tw, th)
            if i < n_done:
                c.blit(array_to_surface(self.shots[i]), r)
                tag = pygame.Rect(r.x + 6, r.y + 6, 24, 24)
                pygame.draw.rect(c, T.INK, tag, border_radius=6)
                T.text(c, "pixel_bold", 14, str(i + 1), (255, 255, 255), center=tag.center)
            elif i == n_done and self.state == COUNTDOWN:
                a = int(120 + 120 * (0.5 + 0.5 * math.sin(self._now() / 180)))
                pygame.draw.rect(c, T.CARD, r, border_radius=8)
                pygame.draw.rect(c, (*T.ACCENT, a), r, 3, border_radius=8)
                T.text(c, "pixel_bold", 28, str(i + 1), T.ACCENT, center=r.center)
            else:
                pygame.draw.rect(c, T.LINE, r, 2, border_radius=8)
                T.text(c, "pixel_bold", 28, str(i + 1), T.LINE, center=r.center)

        T.keycap(c, x, 650, "ESC", "촬영 취소", size=18)

        # 플래시
        if self.state == FLASH:
            a = max(0, 255 - int(255 * self._elapsed() / self.b["flash_ms"]))
            flash = pygame.Surface(T.CANVAS)
            flash.fill((255, 255, 255))
            flash.set_alpha(a)
            c.blit(flash, (0, 0))

    def draw_review(self, c):
        T.logo(c)
        T.steps_bar(c, 1)
        self._strip_left(c)

        x = 560
        T.text(c, "pixel_bold", 18, "CHOOSE YOUR FRAME", T.ACCENT, topleft=(x, 150))
        T.text(c, "bold", 46, "프레임을 골라주세요", T.INK, topleft=(x, 182))
        T.text(c, "regular", 20, "← → 방향키로 색을 바꿀 수 있어요.", T.SUB, topleft=(x, 250))

        sx = x + 34
        for i, th in enumerate(FRAME_THEMES):
            cx = sx + i * 92
            cy = 350
            sel = i == self.theme_idx
            if sel:
                pygame.draw.circle(c, T.ACCENT, (cx, cy), 40, 4)
            pygame.draw.circle(c, th["bg"], (cx, cy), 31)
            pygame.draw.circle(c, T.LINE, (cx, cy), 31, 2)
            pygame.draw.circle(c, th["accent"], (cx + 14, cy + 14), 7)
            T.text(c, "semibold" if sel else "regular", 16, th["name"], T.INK if sel else T.SUB,
                   midtop=(cx, cy + 48))

        y = 470
        T.keycap(c, x, y, "ENTER", "저장하기", dark=True)
        T.keycap(c, x, y + 56, "R", "다시 찍기")
        T.keycap(c, x, y + 112, "ESC", "처음으로")

    def draw_saved(self, c):
        T.logo(c)
        T.steps_bar(c, 2)
        self._strip_left(c)

        x = 560
        # 체크 아이콘 (등장 애니메이션)
        k = min(1.0, self._elapsed() / 250)
        cc = (x + 44, 210)
        pygame.draw.circle(c, T.ACCENT, cc, int(44 * (0.6 + 0.4 * k)))
        if k >= 1.0:
            pygame.draw.lines(c, (255, 255, 255), False,
                              [(cc[0] - 18, cc[1] + 2), (cc[0] - 5, cc[1] + 15), (cc[0] + 20, cc[1] - 13)], 7)

        T.text(c, "bold", 46, "저장 완료!", T.INK, topleft=(x, 280))
        T.text(c, "regular", 20, "사진이 PC에 저장되었어요.", T.SUB, topleft=(x, 344))
        box = pygame.Rect(x, 392, 640, 52)
        pygame.draw.rect(c, T.CARD, box, border_radius=10)
        pygame.draw.rect(c, T.LINE, box, 2, border_radius=10)
        try:
            shown = str(self.saved_path.relative_to(ROOT))
        except ValueError:
            shown = str(self.saved_path)
        f = T.font("regular", 16)
        while f.size(shown)[0] > box.w - 36 and len(shown) > 4:
            shown = "…" + shown[2:]  # 너무 길면 앞부분 생략
        T.text(c, "regular", 16, shown, T.INK, midleft=(box.x + 18, box.centery))

        total = self.b["result_sec"] * 1000
        e = self._elapsed()
        remain = max(0, math.ceil((total - e) / 1000))
        rc = (x + 30, 530)
        T.ring(c, rc, 28, 5, 1 - min(1.0, e / total), T.INK, bg=(*T.LINE, 255))
        T.text(c, "pixel_bold", 22, str(remain), T.INK, center=rc)
        T.text(c, "regular", 20, "초 후 처음 화면으로 돌아가요", T.SUB, midleft=(rc[0] + 44, rc[1]))
        T.keycap(c, x, 610, "SPACE", "바로 처음으로")

    def draw(self):
        c = self.canvas
        c.blit(T.paper_background(), (0, 0))
        if self.state == IDLE:
            self.draw_idle(c)
        elif self.state in (COUNTDOWN, FLASH):
            self.draw_shoot(c)
        elif self.state == REVIEW:
            self.draw_review(c)
        else:
            self.draw_saved(c)
        self._toast(c)

        # 캔버스 -> 창 (비율 유지)
        W, H = self.screen.get_size()
        if (W, H) == T.CANVAS:
            self.screen.blit(c, (0, 0))
        else:
            k = min(W / T.CANVAS[0], H / T.CANVAS[1])
            size = (int(T.CANVAS[0] * k), int(T.CANVAS[1] * k))
            self.screen.fill(T.PAPER)
            self.screen.blit(pygame.transform.smoothscale(c, size), ((W - size[0]) // 2, (H - size[1]) // 2))
        pygame.display.flip()

    # ---------- 메인 루프 ----------
    def run(self):
        running = True
        try:
            while running:
                for ev in pygame.event.get():
                    if ev.type == pygame.QUIT:
                        running = False
                    elif ev.type == pygame.KEYDOWN:
                        running = self.on_key(ev.key)
                    elif ev.type == pygame.VIDEORESIZE and not self.fullscreen:
                        self.win_size = ev.size
                self.update()
                self.draw()
                self.clock.tick(60)
        finally:
            self.cap.stop()
            pygame.quit()


def main():
    ap = argparse.ArgumentParser(description="FPGA 4컷 포토부스")
    ap.add_argument("--fake", action="store_true", help="캡처보드 없이 테스트 패턴 사용")
    ap.add_argument("--config", default=None, help="설정 파일 경로")
    args = ap.parse_args()
    cfg = load_config(args.config) if args.config else load_config()
    Booth(cfg, fake=args.fake).run()


if __name__ == "__main__":
    main()
