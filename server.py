"""نقطة تشغيل خادم الإنتاج (waitress) — تُستخدم في النسخة المُنصّبة (.exe).

- يستمع على جميع عناوين الشبكة المحلية (0.0.0.0) ليتمكّن باقي أجهزة الشبكة من
  الوصول عبر متصفح الويب بدون تثبيت أي برنامج.
- يطبع عنوان IP الخاص بهذا الجهاز ليسهل توزيعه على المستخدمين.
- يفتح متصفح الخادم تلقائياً على http://127.0.0.1:<PORT>.

التشغيل اليدوي (للتطوير):  ``python server.py``
التشغيل بعد التنصيب:        مزدوج‌النقر على أيقونة «نظام إدارة التمارين».
"""
from __future__ import annotations

import os
import socket
import sys
import threading
import time
import webbrowser

from waitress import serve

PORT = int(os.environ.get("LF_PORT", "8005"))
HOST = os.environ.get("LF_HOST", "0.0.0.0")
THREADS = int(os.environ.get("LF_THREADS", "16"))


def _lan_ip() -> str:
    """يحاول اكتشاف عنوان IP المحلي للجهاز على الشبكة."""
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
    except Exception:
        ip = "127.0.0.1"
    finally:
        try:
            s.close()
        except Exception:
            pass
    return ip


def _open_browser_delayed(url: str) -> None:
    time.sleep(1.5)
    try:
        webbrowser.open(url)
    except Exception:
        pass


def _print_banner(ip: str) -> None:
    lines = [
        "",
        "================================================================",
        "  نظام إدارة التمارين — LF Training Evaluation",
        "----------------------------------------------------------------",
        f"  الخادم يعمل الآن على المنفذ: {PORT}",
        f"  من هذا الجهاز:   http://127.0.0.1:{PORT}/",
        f"  من باقي الأجهزة: http://{ip}:{PORT}/",
        "",
        "  لإيقاف الخادم اضغط Ctrl+C ثم أغلق هذه النافذة.",
        "================================================================",
        "",
    ]
    for ln in lines:
        print(ln, flush=True)


def main() -> int:
    from app import create_app

    app = create_app()

    ip = _lan_ip()
    _print_banner(ip)

    threading.Thread(
        target=_open_browser_delayed,
        args=(f"http://127.0.0.1:{PORT}/",),
        daemon=True,
    ).start()

    try:
        serve(app, host=HOST, port=PORT, threads=THREADS, ident="LF-TrainingEvaluation")
    except OSError as e:
        print(f"\n[ERROR] تعذّر تشغيل الخادم على المنفذ {PORT}: {e}", flush=True)
        print("تحقّق من عدم وجود تطبيق آخر يستخدم نفس المنفذ، أو غيّر متغيّر البيئة LF_PORT.", flush=True)
        try:
            input("اضغط Enter للإغلاق…")
        except EOFError:
            pass
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
