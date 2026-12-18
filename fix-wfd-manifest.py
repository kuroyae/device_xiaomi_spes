#!/usr/bin/env python3
"""Remove the bogus .WfdService native dependency before platform signing."""

import hashlib
import os
from pathlib import Path
import struct
import sys
import zipfile


def fix_apk(path):
    temp = path.with_suffix(".apk.tmp")
    with zipfile.ZipFile(path) as source:
        manifest = source.read("AndroidManifest.xml")
        digest = hashlib.sha256(manifest).hexdigest()
        if digest == "a80f89c89690f535e036b8e0089b01548de240aac166b0457990b276b6f4de85":
            return
        # These binary XML offsets are specific to the Android 13 Qualcomm APK.
        if digest != "888f828d356180c516137ff4b26cd7a286af0a4869b3c54fceca9d8dbd3355c6":
            sys.exit("Unexpected WfdService manifest. Review uses-native-library before extracting.")

        # Drop line 38's start/end chunks. The service shares the same name
        # string, so leave the string pool and the service element intact.
        xml = bytearray(manifest[:5240] + manifest[5340:])
        struct.pack_into("<I", xml, 4, len(xml))
        with zipfile.ZipFile(temp, "w") as output:
            for entry in source.infolist():
                # Soong re-signs this android_app_import with the platform key.
                if entry.filename.startswith("META-INF/"):
                    continue
                data = xml if entry.filename == "AndroidManifest.xml" else source.read(entry)
                output.writestr(entry, data)
    os.replace(temp, path)


if __name__ == "__main__":
    fix_apk(Path(sys.argv[1]))
