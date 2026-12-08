"""Verify that NOW.exe loads its bundled QML and accepts local activation."""
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import time

from PyQt6.QtCore import QCoreApplication
from PyQt6.QtNetwork import QLocalSocket

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from now.app import Seat


def wait_for_qml(process, directory):
    server = Seat(directory).name
    socket = QLocalSocket()
    deadline = time.monotonic() + 25
    while process.poll() is None and time.monotonic() < deadline:
        socket.connectToServer(server)
        if socket.waitForConnected(200):
            socket.disconnectFromServer()
            return
        time.sleep(0.15)
    raise RuntimeError(f"NOW.exe did not finish QML startup (exit code {process.poll()}).")


def main():
    app = QCoreApplication(["NOW bundle check"])
    executable = ROOT / "dist" / "NOW" / "NOW.exe"
    with TemporaryDirectory(prefix="NOW bundle 测试 ") as work:
        folder = Path(work).resolve()
        arguments = [str(executable), "--data-dir", str(folder)]
        # Run away from the source tree to verify QML and icons are in the bundle.
        with subprocess.Popen(arguments, cwd=folder) as process:
            try:
                wait_for_qml(process, folder)
                subprocess.run(arguments, cwd=folder, timeout=8, check=True)
                if process.poll() is not None:
                    raise RuntimeError("A second launch exited the original NOW process.")
            finally:
                if process.poll() is None:
                    process.terminate()
                    process.wait(timeout=8)
    print("Bundled NOW.exe rendered its QML and handled a second launch.")


if __name__ == "__main__":
    main()
