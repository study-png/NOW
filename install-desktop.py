#!/usr/bin/python3
"""Install a user-local Linux application menu entry."""
import os
from pathlib import Path
import shutil
import subprocess


def desktop_arg(path):
    s = str(path).replace("%", "%%")
    for char in ('\\', '"', '$', '`'):
        s = s.replace(char, "\\" + char)
    return '"' + s.replace("\\", "\\\\") + '"'


def main():
    root = Path(__file__).resolve().parent
    data = Path(os.environ.get("XDG_DATA_HOME") or (Path.home() / ".local/share"))
    directory = data / "applications"
    directory.mkdir(parents=True, exist_ok=True)
    entry = directory / "now-focus.desktop"
    icon = str(root / "now/assets/now.png").replace("\\", "\\\\")
    entry.write_text(
        "[Desktop Entry]\n"
        "Type=Application\n"
        "Name=NOW\n"
        "GenericName=Focus Timer\n"
        "GenericName[zh_CN]=专注计时器\n"
        "Comment=Focus timer, daily plans and session history\n"
        f"Exec={desktop_arg(root / 'run.sh')}\n"
        f"Icon={icon}\n"
        "Terminal=false\n"
        "Categories=Utility;\n"
        "Keywords=No Other World;Pomodoro;Focus;Timer;番茄钟;专注;\n"
        "StartupWMClass=now-focus\n"
        "StartupNotify=true\n",
        encoding="utf-8",
    )
    if shutil.which("desktop-file-validate"):
        subprocess.run(["desktop-file-validate", str(entry)], check=True)
    if shutil.which("kbuildsycoca6"):
        subprocess.run(["kbuildsycoca6"], check=True)
    print(f"NOW — {entry}")


if __name__ == "__main__":
    main()
