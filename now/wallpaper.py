"""Read local wallpaper metadata and quantize a small thumbnail for accent color."""
import colorsys
import configparser
import os
from pathlib import Path
import subprocess
import sys
from threading import Lock
import time
from urllib.parse import unquote, urlparse

from PIL import Image

DEFAULT_HUE = 214
PHOTO_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".avif", ".heic"}


def user_dir(variable, fallback):
    return Path(os.environ.get(variable) or Path.home() / fallback)


def image_file(value):
    if not value:
        return None
    url = urlparse(value)
    if url.scheme not in {"file", ""} or url.netloc not in {"", "localhost"}:
        return None
    candidate = Path(unquote(url.path))
    if not candidate.is_absolute():
        return None
    if candidate.is_file():
        return candidate
    contents = candidate / "contents" / "images"
    if contents.is_dir():
        images = [entry for entry in contents.iterdir() if entry.suffix.lower() in PHOTO_EXTENSIONS]
        if images:
            return max(images, key=lambda entry: entry.stat().st_size)
    return None


def kde_wallpaper():
    config = user_dir("XDG_CONFIG_HOME", ".config") / "plasma-org.kde.plasma.desktop-appletsrc"
    if not config.is_file():
        return None
    settings = configparser.ConfigParser(interpolation=None, strict=False)
    settings.read(config, encoding="utf-8")
    desktops = [
        group for group in settings.sections()
        if group.startswith("Containments][") and group.count("][") == 1
        and settings[group].get("wallpaperplugin") and settings[group].get("lastscreen") != "-1"
    ]
    desktops.sort(key=lambda name: settings[name].getint("lastscreen", fallback=99))
    for desktop in desktops:
        plugin = settings[desktop]["wallpaperplugin"]
        section = f"{desktop}][Wallpaper][{plugin}][General"
        group = settings[section] if section in settings else {}
        if plugin == "org.kde.potd":
            provider = group.get("provider", "bing")
            cache = user_dir("XDG_CACHE_HOME", ".cache") / "plasma_engine_potd"
            images = [
                entry for entry in cache.glob(f"{provider}:*")
                if entry.is_file() and not entry.name.endswith(".json")
            ]
            if images:
                return max(images, key=lambda entry: (entry.stat().st_mtime, entry.stat().st_size))
        if plugin in {"org.kde.image", "org.kde.slideshow"}:
            chosen = image_file(group.get("currentimage") or group.get("image"))
            if chosen:
                return chosen
    return None


def gnome_wallpaper():
    if "GNOME" not in os.environ.get("XDG_CURRENT_DESKTOP", "").upper():
        return None
    try:
        def setting(schema, key):
            return subprocess.check_output(
                ["gsettings", "get", schema, key], text=True, stderr=subprocess.DEVNULL, timeout=2,
            ).strip().strip("'")
        dark = setting("org.gnome.desktop.interface", "color-scheme") == "prefer-dark"
        key = "picture-uri-dark" if dark else "picture-uri"
        return image_file(setting("org.gnome.desktop.background", key))
    except (OSError, subprocess.SubprocessError):
        return None


def windows_wallpaper():
    from ctypes import create_unicode_buffer, windll

    # SPI_GETDESKWALLPAPER returns a Unicode path of at most MAX_PATH characters.
    buffer = create_unicode_buffer(260)
    if windll.user32.SystemParametersInfoW(0x0073, len(buffer), buffer, 0) and buffer.value:
        candidate = Path(buffer.value)
        if candidate.is_file():
            return candidate
    return None


def accent_hue(path):
    with Image.open(path) as image:
        image.thumbnail((90, 90))
        sample = image.convert("RGB").quantize(colors=16)
        palette = sample.getpalette()
        candidates = []
        for count, index in sample.getcolors() or []:
            red, green, blue = palette[index * 3:index * 3 + 3]
            hue, saturation, value = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)
            if saturation > .16 and .16 < value < .98:
                weight = count * saturation ** .8 * (1 - abs(.67 - value))
                candidates.append((weight, round(hue * 360)))
        return max(candidates)[1] if candidates else DEFAULT_HUE


class WallpaperColor:
    def __init__(self):
        self.next_check = 0
        self.signature = None
        self.value = None
        self.lock = Lock()

    def hue(self):
        with self.lock:
            now = time.monotonic()
            if now < self.next_check:
                return self.value
            self.next_check = now + 15
            try:
                path = windows_wallpaper() if sys.platform == "win32" else kde_wallpaper() or gnome_wallpaper()
                if path is None:
                    self.signature = self.value = None
                else:
                    details = path.stat()
                    signature = (path, details.st_mtime_ns, details.st_size)
                    if signature != self.signature:
                        self.value = accent_hue(path)
                        self.signature = signature
            except (OSError, ValueError, configparser.Error, Image.DecompressionBombError):
                self.signature = self.value = None
            return self.value
