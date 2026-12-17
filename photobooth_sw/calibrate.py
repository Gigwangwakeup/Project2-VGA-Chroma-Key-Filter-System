"""캡처 장치 확인 + 크롭 영역 지정 도구.

  python calibrate.py --list     연결된 캡처 장치 번호/해상도 나열
  python calibrate.py            config 의 장치를 열어 크롭 영역 지정

창 조작:
  A      검은 테두리 자동 감지
  D      마우스 드래그로 직접 지정 (드래그 후 ENTER/SPACE, 취소는 C)
  N      크롭 해제 (전체 화면 사용)
  S      config.yaml 에 저장
  ESC/Q  종료
"""
import argparse

import cv2
import numpy as np

from booth.capture import to_source
from booth.config import load_config, save_crop


def list_devices(max_index=8):
    print("장치 검색 중...")
    for i in range(max_index):
        cap = cv2.VideoCapture(i, cv2.CAP_DSHOW)
        if cap.isOpened():
            ok, frame = cap.read()
            size = f"{frame.shape[1]}x{frame.shape[0]}" if ok else "프레임 읽기 실패"
            print(f"  [{i}] 열림 - 기본 해상도 {size}")
        cap.release()
    print("config.yaml 의 capture.device 에 캡처보드 번호를 넣으세요.")


def auto_detect(frame, thresh=24):
    """검은 테두리를 제외한 실제 영상 영역 (x, y, w, h)."""
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    ys, xs = np.where(gray > thresh)
    if len(xs) == 0:
        return None
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    return [int(x0), int(y0), int(x1 - x0), int(y1 - y0)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", action="store_true")
    args = ap.parse_args()
    if args.list:
        list_devices()
        return

    cfg = load_config()
    c = cfg["capture"]
    src_w, src_h = cfg["source"]["width"], cfg["source"]["height"]
    cap = cv2.VideoCapture(c["device"], cv2.CAP_DSHOW)
    if c.get("fourcc"):
        cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*c["fourcc"]))
    cap.set(cv2.CAP_PROP_FRAME_WIDTH, c["width"])
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, c["height"])
    if not cap.isOpened():
        print(f"장치 {c['device']} 를 열 수 없음. --list 로 번호를 확인하세요.")
        return

    crop = c.get("crop")
    print(__doc__)
    while True:
        ok, frame = cap.read()
        if not ok:
            print("프레임 읽기 실패")
            break
        view = frame.copy()
        if crop:
            x, y, w, h = crop
            cv2.rectangle(view, (x, y), (x + w, y + h), (160, 90, 255), 2)
        info = f"{frame.shape[1]}x{frame.shape[0]}  crop={crop}  [A]auto [D]drag [N]none [S]save [Q]quit"
        cv2.putText(view, info, (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 255, 0), 2)
        disp = cv2.resize(view, (960, int(960 * frame.shape[0] / frame.shape[1])))
        cv2.imshow("capture (scaled)", disp)

        # 결과 미리보기: 160x120 을 x4 Nearest 확대
        src = cv2.cvtColor(to_source(frame, crop, src_w, src_h), cv2.COLOR_RGB2BGR)
        cv2.imshow("result 160x120 (x4)",
                   cv2.resize(src, (src_w * 4, src_h * 4), interpolation=cv2.INTER_NEAREST))

        k = cv2.waitKey(1) & 0xFF
        if k in (27, ord("q")):
            break
        elif k == ord("a"):
            crop = auto_detect(frame)
            print("자동 감지:", crop)
        elif k == ord("d"):
            r = cv2.selectROI("drag crop", frame, showCrosshair=True)
            cv2.destroyWindow("drag crop")
            if r[2] > 0 and r[3] > 0:
                crop = [int(v) for v in r]
            print("직접 지정:", crop)
        elif k == ord("n"):
            crop = None
        elif k == ord("s"):
            save_crop(crop)
            print("config.yaml 저장:", crop)

    cap.release()
    cv2.destroyAllWindows()


if __name__ == "__main__":
    main()
