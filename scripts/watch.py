"""Publish Odin UI modules to one persistent ZGX window."""
import os
from pathlib import Path
import signal
import shutil
import tempfile
import subprocess
import sys
import time


def snapshot():
    paths = []
    for folder in ("kit", "src", "assets/zeron"):
        paths.extend(Path(folder).rglob("*"))
    result = {}
    for path in paths:
        try:
            if path.is_file():
                stat = path.stat()
                result[path] = stat.st_mtime_ns, stat.st_size, stat.st_ino
        except FileNotFoundError:
            pass  # An editor may replace a file while we scan.
    return result


def stop(child):
    if child is None or child.poll() is not None:
        return
    child.terminate()
    try:
        child.wait(timeout=2)
    except subprocess.TimeoutExpired:
        child.kill()
        child.wait()


def build(root, package, output, *flags):
    return subprocess.run([
        ".tools/opm", "build", str(root / package), "-define:ZGX_SHARED=true",
        f"-out:{root / output}", *flags,
    ]).returncode == 0


def prepare(root):
    # The pinned Odin bindings keep the builder private. Extend a local copy
    # for the development host only, leaving the opm cache untouched.
    shutil.copytree(".opm/libs/zgx", root / "zgx")
    shutil.copyfile("scripts/live/bridge.odin", root / "zgx/live.odin")
    (root / "host").mkdir()
    shutil.copyfile("scripts/live/host.odin", root / "host/main.odin")
    (root / "assets").symlink_to(Path("assets").resolve())
    shutil.copyfile(".opm/foreign/zgx/macos-arm64/shared/libzgx_c.dylib", root / "libzgx_c.dylib")
    return build(root, "host", "studio")


def publish(root, index):
    for package in ("src", "kit"):
        target = root / package
        if target.exists():
            shutil.rmtree(target)
        target.mkdir()
        for source in Path(package).glob("*.odin"):
            if not source.name.endswith("_test.odin"):
                code = source.read_text().replace('"libs:zgx"', '"../zgx"')
                (target / source.name).write_text(code)
    shutil.copyfile("scripts/live/guest.odin", root / "src/live.odin")
    pending = "pending.dylib"
    # Darwin coalesces weak symbols across loaded images, even with RTLD_LOCAL.
    # Export only the bridge so each UI keeps its own Odin runtime and
    # thread-local cleanup registry for as long as callbacks can use it.
    exports = "-Wl,-exported_symbol,_studio_render,-exported_symbol,_studio_save,-exported_symbol,_studio_retire"
    if not build(root, "src", pending, "-build-mode:dll", "-no-entry-point",
                 f"-extra-linker-flags:{exports}"):
        return False
    (root / pending).replace(root / f"{index}.dylib")
    return True


def watch(args):
    with tempfile.TemporaryDirectory(prefix="live-", dir="build") as directory:
        root = Path(directory).resolve()
        if not prepare(root):
            return 1
        child = previous = None
        index = 0
        try:
            while child is None or child.poll() is None:
                current = snapshot()
                if current != previous:
                    time.sleep(0.10)
                    if snapshot() != current:
                        continue
                    previous = current
                    started = time.monotonic()
                    try:
                        ready = publish(root, index)
                    except FileNotFoundError:
                        continue
                    if ready:
                        index += 1
                        if child is None:
                            child = subprocess.Popen([root / "studio", root, *args])
                        elapsed = round(1000 * (time.monotonic() - started))
                        print(f"UI {index} built in {elapsed} ms · PID {child.pid}", flush=True)
                    else:
                        print("Build failed. Waiting for the next save.", flush=True)
                time.sleep(0.16)
        finally:
            stop(child)
        return child.returncode


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, signal.default_int_handler)
    try:
        sys.exit(watch(sys.argv[1:]))
    except KeyboardInterrupt:
        pass
