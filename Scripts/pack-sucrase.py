#!/usr/bin/env python3
"""Rebuild or verify the checked-in Blood stream without touching the npm source."""
import argparse
import hashlib
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import zlib

scripts = Path(__file__).resolve().parent
source = scripts.parent / "Sources/CodexBarCore/Resources/Plugins/sucrase-3.35.1.min.js"
target = source.with_suffix(".js.blood")
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--write", action="store_true", help="compile with Blood and replace the resource")
parser.add_argument("--app", type=Path, help="verify the packaged app and helper")
args = parser.parse_args()
raw = source.read_bytes()
source_hash = "4d997e15b72cbc9ccf6e743c30c6eb48bf4533f6709852367b40766be5eba70b"
if len(raw) != 295215 or hashlib.sha256(raw).hexdigest() != source_hash:
    raise SystemExit("Unexpected Sucrase input. Review source and update decoder pins before packing.")

if args.write:
    compiler = os.environ.get("BLOOD", Path.home() / ".local/opt/blood-0.0.24/blood")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        project = shutil.copytree(scripts / "sucrase-pack", root / "pack")
        subprocess.run([compiler, "--db", root / "db", "build", "--release", "--opt", "z",
                        "-o", root / "packer"], cwd=project, check=True,
                       env=dict(os.environ, BLOOD_TOOLCHAIN="local"))
        stream = subprocess.check_output([root / "packer"], input=raw)
    packed = b"\x78\xda" + stream + struct.pack(">I", zlib.adler32(raw))
else:
    packed = target.read_bytes()

digest = hashlib.sha256(packed).hexdigest()
if not args.write and digest != "de8db4f8bb6519237abef25d4bed3e3fead20b56b939f1c220f8d14c4eaa8c10":
    raise SystemExit("Unexpected Blood stream. Run Scripts/pack-sucrase.py --write with Blood 0.0.24.")

if args.app:
    bundle = "CodexBar_CodexBarCore.bundle"
    resources = args.app / "Contents/Resources" / bundle
    helper = args.app / "Contents/Helpers" / bundle
    files = list(args.app.rglob("sucrase-*.min.js*"))
    if (not helper.samefile(resources) or len(files) != 1 or files[0].name != target.name
            or resources not in files[0].parents or files[0].read_bytes() != packed):
        raise SystemExit("Expected one shared, up-to-date packed Sucrase in the application")

decoder = zlib.decompressobj()
if (decoder.decompress(packed, len(raw) + 1) != raw or not decoder.eof or decoder.unused_data):
    raise SystemExit("Stale or corrupt Sucrase resource")
if args.write:
    target.write_bytes(packed)
print(len(packed), digest)
