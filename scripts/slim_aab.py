#!/usr/bin/env python3
"""قص الـAAB لحجم الرفع على Play.

بيتشال:
  * BUNDLE-METADATA  — رموز الديباج (libflutter/libapp .sym) وproguard map.
  * META-INF         — التوقيع القديم (بيتعاد التوقيع بعد كده بـjarsigner).
  * base/lib/x86*, base/lib/x86_64* — مكتبات المحاكي.

المهم: لما نشيل مجلد ABI لازم نشيله كمان من base/native.pb، وإلا bundletool
بيرفض الباندل: "Targeted directory 'lib/x86_64' is empty."
"""
import sys
import zipfile

DROP_PREFIXES = ('BUNDLE-METADATA/', 'META-INF/')
DROP_ABI_PREFIXES = ('base/lib/x86/', 'base/lib/x86_64/')
NATIVE_PB = 'base/native.pb'


def _varint(value):
    out = bytearray()
    while True:
        b = value & 0x7F
        value >>= 7
        out.append(b | (0x80 if value else 0))
        if not value:
            return bytes(out)


def strip_native_pb(data, abi_prefix):
    """يشيل entry واحد (field 1, length-delimited) اللي مساره بيبدأ بـabi_prefix."""
    out = bytearray()
    i, dropped = 0, 0
    while i < len(data):
        key = data[i]
        i += 1
        if key != 0x0A:
            raise SystemExit('native.pb: unexpected field key 0x%02x at %d' % (key, i - 1))
        length, shift = 0, 0
        while True:
            b = data[i]
            i += 1
            length |= (b & 0x7F) << shift
            shift += 7
            if not b & 0x80:
                break
        payload = data[i:i + length]
        i += length
        if abi_prefix.encode() in payload[:len(abi_prefix) + 4]:
            dropped += 1
            continue
        out.append(0x0A)
        out += _varint(len(payload))
        out += payload
    return bytes(out), dropped


def main(path):
    with zipfile.ZipFile(path) as src:
        infos = src.infolist()
        names = [i.filename for i in infos]
        files = [n for n in names if not n.endswith('/')]

        keep, skipped = [], []
        for info in infos:
            name = info.filename
            if any(name.startswith(p) for p in DROP_PREFIXES + DROP_ABI_PREFIXES):
                skipped.append(name)
                continue
            if name.endswith('/') and not any(f.startswith(name) for f in files):
                skipped.append(name)  # مجلد فاضي
                continue
            keep.append(info)

        keep_names = {i.filename for i in keep}
        for d in list(keep_names):
            if not d.endswith('/') and d.count('/'):
                pass

        tmp = path + '.slim'
        with zipfile.ZipFile(tmp, 'w') as dst:
            for info in keep:
                data = src.read(info.filename)
                if info.filename == NATIVE_PB:
                    for abi in ('lib/x86_64', 'lib/x86'):
                        data, n = strip_native_pb(data, abi)
                        if n:
                            print('native.pb: removed %d targeting entry for %s' % (n, abi))
                dst.writestr(info, data)

    import os
    os.replace(tmp, path)
    print('removed %d entries (BUNDLE-METADATA/META-INF/x86 libs)' % len(skipped))


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit('usage: slim_aab.py path/to/app-release.aab')
    main(sys.argv[1])
