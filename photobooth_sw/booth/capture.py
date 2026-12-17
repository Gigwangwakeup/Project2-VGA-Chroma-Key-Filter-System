"""캡처보드 입력 스레드.

백그라운드에서 계속 프레임을 읽어 '가장 최신 프레임'만 보관한다.
get_frame() 은 크롭 + 160x120 축소가 끝난 RGB numpy 배열 (H, W, 3) 을 준다.
"""
import threading
import time

import cv2
import numpy as np


def to_source(frame_bgr, crop, src_w, src_h):
    """캡처 프레임(BGR) -> 크롭 -> 원본 해상도(160x120) RGB."""
    if crop:
        x, y, w, h = crop
        frame_bgr = frame_bgr[y : y + h, x : x + w]
    # FPGA 가 4x4 로 키운 블록을 평균내어 원래 픽셀로 되돌림
    small = cv2.resize(frame_bgr, (src_w, src_h), interpolation=cv2.INTER_AREA)
    return cv2.cvtColor(small, cv2.COLOR_BGR2RGB)


class Capture:
    def __init__(self, cfg):
        c = cfg["capture"]
        self.device = c["device"]
        self.req_w, self.req_h = c["width"], c["height"]
        self.fourcc = c.get("fourcc")
        self.crop = c.get("crop")
        self.src_w = cfg["source"]["width"]
        self.src_h = cfg["source"]["height"]

        self._lock = threading.Lock()
        self._frame = None
        self._frame_time = 0.0
        self._running = False
        self._thread = None
        self.connected = False
        self.actual_size = None  # 캡처보드가 실제로 준 해상도

    # ---- 장치 열기 ----
    def _open(self):
        cap = cv2.VideoCapture(self.device, cv2.CAP_DSHOW)
        if not cap.isOpened():
            cap.release()
            return None
        if self.fourcc:
            cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*self.fourcc))
        cap.set(cv2.CAP_PROP_FRAME_WIDTH, self.req_w)
        cap.set(cv2.CAP_PROP_FRAME_HEIGHT, self.req_h)
        cap.set(cv2.CAP_PROP_BUFFERSIZE, 1)
        return cap

    def _loop(self):
        cap = None
        while self._running:
            if cap is None:
                cap = self._open()
                if cap is None:
                    self.connected = False
                    time.sleep(1.0)  # 장치 없으면 1초마다 재시도
                    continue
            ok, frame = cap.read()
            if not ok or frame is None:
                self.connected = False
                cap.release()
                cap = None
                time.sleep(0.5)
                continue
            self.connected = True
            self.actual_size = (frame.shape[1], frame.shape[0])
            img = to_source(frame, self.crop, self.src_w, self.src_h)
            with self._lock:
                self._frame = img
                self._frame_time = time.time()
        if cap is not None:
            cap.release()

    def start(self):
        self._running = True
        self._thread = threading.Thread(target=self._loop, daemon=True)
        self._thread.start()
        return self

    def stop(self):
        self._running = False
        if self._thread:
            self._thread.join(timeout=2.0)

    def get_frame(self):
        """최신 프레임 복사본. 1초 넘게 새 프레임이 없으면 None (신호 없음)."""
        with self._lock:
            if self._frame is None or time.time() - self._frame_time > 1.0:
                return None
            return self._frame.copy()


class FakeCapture:
    """하드웨어 없이 테스트용: RGB444 로 양자화된 움직이는 패턴."""

    def __init__(self, cfg):
        self.src_w = cfg["source"]["width"]
        self.src_h = cfg["source"]["height"]
        self.connected = True
        self.actual_size = (self.src_w * 4, self.src_h * 4)
        self._t0 = time.time()

    def start(self):
        return self

    def stop(self):
        pass

    def get_frame(self):
        t = time.time() - self._t0
        w, h = self.src_w, self.src_h
        xs = np.linspace(0, 1, w)[None, :]
        ys = np.linspace(0, 1, h)[:, None]
        r = (np.sin(xs * 6 + t * 2) * 0.5 + 0.5) * np.ones_like(ys)
        g = (np.sin(ys * 6 + t * 1.3) * 0.5 + 0.5) * np.ones_like(xs)
        b = (np.sin((xs + ys) * 5 - t) * 0.5 + 0.5)
        img = np.stack([r, g, b], axis=-1)
        # 움직이는 원 (피사체 흉내)
        cx = w / 2 + np.sin(t) * w / 4
        cy = h / 2 + np.cos(t * 0.7) * h / 6
        yy, xx = np.mgrid[0:h, 0:w]
        img[(xx - cx) ** 2 + (yy - cy) ** 2 < 20 ** 2] = (1.0, 0.85, 0.6)
        # RGB444 양자화 (채널당 16단계)
        img = (np.floor(img * 15.999) * 17).astype(np.uint8)
        return img
