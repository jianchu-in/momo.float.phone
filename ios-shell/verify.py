"""Check the iPhone payload before publishing an unsigned package."""
import hashlib
import plistlib
import struct
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as archive:
    assert archive.testzip() is None
    root = "Payload/Float.app/"
    assert not any(name.endswith("embedded.mobileprovision") or "_CodeSignature" in name
                   for name in archive.namelist())
    info = plistlib.loads(archive.read(root + "Info.plist"))
    assert info["CFBundleIdentifier"] == "in.jianchu.float.phone"
    assert info["MinimumOSVersion"] == "16.0"
    assert info["CFBundleSupportedPlatforms"] == ["iPhoneOS"]
    name = root + info["CFBundleExecutable"]
    assert (archive.getinfo(name).external_attr >> 16) & 0o111
    binary = archive.read(name)
    magic, cpu, _, kind, count = struct.unpack_from("<5I", binary)
    assert (magic, cpu, kind) == (0xfeedfacf, 0x100000c, 2)
    offset, device = 32, False
    for _ in range(count):
        command, size = struct.unpack_from("<II", binary, offset)
        assert size >= 8 and offset + size <= len(binary)
        if command == 0x32:  # LC_BUILD_VERSION, PLATFORM_IOS
            device = struct.unpack_from("<II", binary, offset+8) == (2, 16 << 16)
        assert command != 0x1d, "unexpected embedded signature"
        offset += size
    assert device
    assert b"https://momofloat-phone.netlify.app/" in binary
    for scale in (2, 3):
        png = archive.read(root + f"AppIcon60x60@{scale}x.png")
        assert struct.unpack_from(">II", png, 16) == (60*scale, 60*scale)
    print("Verified unsigned iPhone payload", hashlib.sha256(binary).hexdigest())
