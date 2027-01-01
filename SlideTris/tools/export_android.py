"""Export SlideTris with narrowly scoped Android text-to-speech visibility."""

import argparse
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import zipfile

TTS_ACTION = "android.intent.action.TTS_SERVICE"
ANDROID_NAMESPACE = "http://schemas.android.com/apk/res/android"
NO_INDEX = 0xFFFFFFFF


def add_tts_query(manifest: bytes) -> bytes:
    """Insert a manifest query into the stock Godot Android binary XML."""
    xml_type, xml_header_size, xml_size = struct.unpack_from("<HHI", manifest)
    pool_start = xml_header_size
    pool_type, pool_header_size, pool_size = struct.unpack_from("<HHI", manifest, pool_start)
    count, styles, flags, strings_start, styles_start = struct.unpack_from(
        "<5I", manifest, pool_start + 8
    )
    if (xml_type, xml_header_size, xml_size, pool_type, pool_header_size) != (
        3, 8, len(manifest), 1, 28
    ) or styles or styles_start or flags or strings_start != 28 + 4 * count:
        raise ValueError("Expected the stock Godot template's unstyled UTF-16 manifest pool")

    elements_start = pool_start + pool_size
    pool_data = bytearray(manifest[pool_start + strings_start:elements_start])
    offsets = list(struct.unpack_from(f"<{count}I", manifest, pool_start + pool_header_size))
    names = []
    for offset in offsets:
        length, = struct.unpack_from("<H", pool_data, offset)
        if length & 0x8000:
            raise ValueError("Unexpected long manifest string")
        names.append(pool_data[offset + 2:offset + 2 + length * 2].decode("utf-16-le"))
    if TTS_ACTION in names:
        return manifest

    map_type, map_header_size, map_size = struct.unpack_from("<HHI", manifest, elements_start)
    if (map_type, map_header_size) != (0x180, 8):
        raise ValueError("The manifest is missing its resource map")
    resource_ids = struct.unpack_from(
        f"<{(map_size - 8) // 4}I", manifest, elements_start + map_header_size
    )
    android_name = resource_ids.index(0x01010003)
    android_namespace = names.index(ANDROID_NAMESPACE)

    def string_index(value: str) -> int:
        if value not in names:
            offsets.append(len(pool_data))
            names.append(value)
            encoded = value.encode("utf-16-le")
            pool_data.extend(struct.pack("<H", len(encoded) // 2) + encoded + b"\0\0")
        return names.index(value)

    def node(kind: int, data: bytes) -> bytes:
        return struct.pack("<HHIII", kind, 16, 16 + len(data), 0, NO_INDEX) + data

    def start(name: str, attribute: bytes = b"") -> bytes:
        data = struct.pack("<II6H", NO_INDEX, string_index(name), 20, 20,
                           int(bool(attribute)), 0, 0, 0)
        return node(0x102, data + attribute)

    def end(name: str) -> bytes:
        return node(0x103, struct.pack("<II", NO_INDEX, string_index(name)))

    application = names.index("application")
    existing_queries = names.index("queries") if "queries" in names else -1
    insertion = None
    wrapping = True
    cursor = elements_start + map_size
    while cursor < len(manifest):
        kind, _, size = struct.unpack_from("<HHI", manifest, cursor)
        if size < 8 or cursor + size > len(manifest):
            raise ValueError("Invalid manifest chunk size")
        if kind == 0x102:
            name, = struct.unpack_from("<I", manifest, cursor + 20)
            if name == existing_queries:
                insertion, wrapping = cursor + size, False
                break
            if name == application:
                insertion = cursor
                break
        cursor += size
    if insertion is None:
        raise ValueError("Could not locate the manifest application element")

    action = string_index(TTS_ACTION)
    attribute = struct.pack("<IIIHBBI", android_namespace, android_name, action,
                            8, 0, 3, action)
    query = start("intent") + start("action", attribute) + end("action") + end("intent")
    if wrapping:
        query = start("queries") + query + end("queries")
    pool_data.extend(b"\0" * (-len(pool_data) % 4))
    table = struct.pack(f"<{len(offsets)}I", *offsets)
    strings_start = pool_header_size + len(table)
    pool = struct.pack("<HH6I", pool_type, pool_header_size, strings_start + len(pool_data),
                       len(offsets), 0, flags, strings_start, 0) + table + pool_data
    body = pool + manifest[elements_start:insertion] + query + manifest[insertion:]
    return struct.pack("<HHI", xml_type, xml_header_size, xml_header_size + len(body)) + body


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--template", type=Path, required=True, help="Godot android_debug.apk")
    parser.add_argument("output", type=Path, help="Path for the signed debug APK")
    args = parser.parse_args()

    project = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
        temp = Path(tmp)
        template = temp / "android_debug.apk"
        with zipfile.ZipFile(args.template) as source, zipfile.ZipFile(template, "w") as target:
            for member in source.infolist():
                if member.filename == "AndroidManifest.xml":
                    target.writestr(member, add_tts_query(source.read(member)))
                else:
                    with source.open(member) as incoming, target.open(member, "w") as outgoing:
                        shutil.copyfileobj(incoming, outgoing)
        staging = temp / "project"
        shutil.copytree(project, staging, ignore=shutil.ignore_patterns(".godot", "build", "tools", "tests"))
        preset = staging / "export_presets.cfg"
        preset.write_text(preset.read_text().replace(
            "[preset.0.options]", f'[preset.0.options]\n\ncustom_template/debug="{template.as_posix()}"', 1
        ))
        godot = ["godot", "--headless", "--path", str(staging)]
        subprocess.run([*godot, "--editor", "--import", "--quit"], check=True)
        subprocess.run([*godot, "--export-debug", "Android", str(temp / output.name)], check=True)
        (temp / output.name).replace(output)
        signature = temp / (output.name + ".idsig")
        installed_signature = output.with_name(signature.name)
        if signature.exists():
            signature.replace(installed_signature)
        else:
            installed_signature.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
