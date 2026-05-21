# -*- mode: python ; coding: utf-8 -*-
# PyInstaller spec — يبني server.exe + توابعه ويحزم القوالب والملفات الثابتة.
#
# الاستخدام:  pyinstaller LF_TrainingEvaluation.spec --noconfirm

from PyInstaller.utils.hooks import collect_all, collect_submodules

block_cipher = None

# جمع الملفات الديناميكية لمكتبات اعتيادية يصعب اكتشاف ملحقاتها تلقائياً
datas = []
binaries = []
hiddenimports = []

for pkg in ("waitress", "passlib", "openpyxl", "pypdf", "lxml"):
    try:
        d, b, h = collect_all(pkg)
        datas += d
        binaries += b
        hiddenimports += h
    except Exception:
        pass

# قوالب وملفات الستاتيك التابعة لحزمة app
datas += [
    ("app/templates", "app/templates"),
    ("app/static", "app/static"),
]

# وحدات SQLAlchemy السرية
hiddenimports += collect_submodules("sqlalchemy")
hiddenimports += [
    "sqlalchemy.dialects.sqlite",
    "sqlalchemy.dialects.sqlite.pysqlite",
    "sqlalchemy.pool",
    "sqlalchemy.event",
]

a = Analysis(
    ["server.py"],
    pathex=["."],
    binaries=binaries,
    datas=datas,
    hiddenimports=hiddenimports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=["tkinter", "PyQt5", "PyQt6", "PySide2", "PySide6"],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)
pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name="LF_TrainingEvaluation",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=True,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)
coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name="LF_TrainingEvaluation",
)
