"""Build a self-contained Windows x64 folder with the matching Python runtime."""
from pathlib import Path
import subprocess
import sys
import sysconfig

ROOT = Path(__file__).resolve().parents[1]


def main():
    if sys.platform != "win32" or sysconfig.get_platform() != "win-amd64":
        raise SystemExit("Run the Windows build with x64 Python on Windows.")
    command = [
        sys.executable, "-m", "PyInstaller",
        "--noconfirm", "--onedir", "--windowed", "--name=NOW",
        "--paths", str(ROOT),
        "--specpath", str(ROOT / "build"),
        "--workpath", str(ROOT / "build" / "pyinstaller"),
        "--distpath", str(ROOT / "dist"),
        "--icon", str(ROOT / "now" / "assets" / "now.png"),
        "--hidden-import", "PyQt6.QtQuick",
        "--add-data", f"{ROOT / 'now' / 'qml'}:now/qml",
        "--add-data", f"{ROOT / 'now' / 'assets' / 'now.png'}:now/assets",
        str(ROOT / "scripts" / "windows_entry.py"),
    ]
    subprocess.run(command, cwd=ROOT, check=True)
    print(ROOT / "dist" / "NOW" / "NOW.exe")


if __name__ == "__main__":
    main()
