"""Audit the local, indexed Blender exports used by ROMA. No external dependencies."""
import hashlib
import json
import math
from pathlib import Path
import struct

ART = Path(__file__).resolve().parents[1] / "art"
PORTRAITS = ("caesar", "octavian", "augustus", "antony", "agrippa", "pompey", "cleopatra")


def check(ok, label):
    if not ok:
        raise ValueError(label)


def inspect(path):
    raw = path.read_bytes()
    sig, version, length, size, kind = struct.unpack_from("<4sIII4s", raw)
    check((sig, version, length, kind) == (b"glTF", 2, len(raw), b"JSON"), path)
    doc = json.loads(raw[20:20+size])
    count, tag = struct.unpack_from("<I4s", raw, 20 + size)
    body = memoryview(raw)[28 + size:]
    check(len(body) == count and tag == b"BIN\0" and len(doc["buffers"]) == 1, path)

    def decode(key):
        acc = doc["accessors"][key]
        view = doc["bufferViews"][acc["bufferView"]]
        width = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[acc["type"]]
        shape = struct.Struct("<" + str(width) + {5121: "B", 5123: "H", 5125: "I", 5126: "f"}[acc["componentType"]])
        stride = view.get("byteStride", shape.size)
        base = view.get("byteOffset", 0)
        start = base + acc.get("byteOffset", 0)
        limit = start + stride * (acc["count"] - 1) + shape.size
        check(base <= start < limit <= base + view["byteLength"] <= count, path)
        check(stride >= shape.size and "sparse" not in acc and view["buffer"] == 0, path)
        return [shape.unpack_from(body, start + i * stride) for i in range(acc["count"])]

    vertices = triangles = flat = 0
    ymin, ymax = math.inf, -math.inf
    for mesh in doc["meshes"]:
        for face in mesh["primitives"]:
            check(face.get("mode", 4) == 4, path)
            attrs = face["attributes"]
            pos = decode(attrs["POSITION"])
            normal = decode(attrs["NORMAL"])
            colors = decode(attrs["COLOR_0"])
            check(len(pos) == len(normal) == len(colors), path)
            check(all(math.isfinite(x) for v in pos + normal + colors for x in v), path)
            check(all(.99 < math.hypot(*v) < 1.01 for v in normal), path)
            idx = [j for j, in decode(face["indices"])]
            check(len(idx) % 3 == 0 and min(idx) >= 0 and max(idx) < len(pos), path)
            vertices += len(pos)
            triangles += len(idx) // 3
            ymin = min(ymin, min(v[1] for v in pos))
            ymax = max(ymax, max(v[1] for v in pos))
            for i in range(0, len(idx), 3):
                a, b, c = (pos[j] for j in idx[i:i + 3])
                u, v, w = (x - y for x, y in zip(b, a))
                p, q, r = (x - y for x, y in zip(c, a))
                if math.hypot(v*r - w*q, w*p - u*r, u*q - v*p) < 1e-12:
                    flat += 1
    return dict(bytes=len(raw), meshes=len(doc["meshes"]), vertices=vertices, triangles=triangles,
                degenerate=flat, local_height_m=round(ymax-ymin, 4), skins=len(doc.get("skins", [])),
                animations=len(doc.get("animations", [])), sha256=hashlib.sha256(raw).hexdigest())


def audit():
    names = ["barge", "libra", "portus", "sounding", "harpax"] + ["regalia/" + name for name in PORTRAITS]
    rows = {name: inspect(ART / (name + ".glb")) for name in names}
    check(len({row["sha256"] for row in rows.values()}) == len(names), "Repeated file")
    return rows


if __name__ == "__main__":
    print(json.dumps(audit(), indent=2))
