#!/usr/bin/env python3
"""Writes game/models/props/capsule.glb and box.glb: a capsule (radius 0.5, 2 m tall end to end) and a 1 m cube, each with one plain material (the demo's own, public domain: CC0).

The walkers and the links of the atrium's chain use the capsule, the chain's beam uses the cube; the materials of materials/ replace the plain one.
"""
import json, math, struct, sys


def write_glb(path, name, positions, normals, uvs, indices):
    pos = b"".join(struct.pack("<3f", *p) for p in positions)
    nor = b"".join(struct.pack("<3f", *n) for n in normals)
    uv = b"".join(struct.pack("<2f", *t) for t in uvs)
    idx = b"".join(struct.pack("<I", i) for i in indices)
    blob = pos + nor + uv + idx
    views = [
        {"buffer": 0, "byteOffset": 0, "byteLength": len(pos), "target": 34962},
        {"buffer": 0, "byteOffset": len(pos), "byteLength": len(nor), "target": 34962},
        {"buffer": 0, "byteOffset": len(pos) + len(nor), "byteLength": len(uv), "target": 34962},
        {"buffer": 0, "byteOffset": len(pos) + len(nor) + len(uv), "byteLength": len(idx), "target": 34963},
    ]
    count = len(positions)
    lows = [min(p[i] for p in positions) for i in range(3)]
    highs = [max(p[i] for p in positions) for i in range(3)]
    gltf = {
        "asset": {"version": "2.0", "generator": "tools/make-props.py"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0, "name": name}],
        "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
        "materials": [{"name": "plain", "pbrMetallicRoughness": {"baseColorFactor": [0.8, 0.8, 0.8, 1], "metallicFactor": 0, "roughnessFactor": 0.5}}],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": count, "type": "VEC3", "min": lows, "max": highs},
            {"bufferView": 1, "componentType": 5126, "count": count, "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": count, "type": "VEC2"},
            {"bufferView": 3, "componentType": 5125, "count": len(indices), "type": "SCALAR"},
        ],
        "bufferViews": views,
        "buffers": [{"byteLength": len(blob)}],
    }
    text = json.dumps(gltf, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    blob += b"\0" * (-len(blob) % 4)
    out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(text) + 8 + len(blob))
    out += struct.pack("<II", len(text), 0x4E4F534A) + text
    out += struct.pack("<II", len(blob), 0x004E4942) + blob
    open(path, "wb").write(out)
    print(path, len(out), "bytes")


def capsule():
    """Radius 0.5 and a straight part of 1 m: 2 m tall, centred on its origin, a lathe of 12 rings on each cap and 32 segments."""
    positions, normals, uvs, indices = [], [], [], []
    segments, cap_rings = 32, 12
    # The profile from the bottom pole to the top pole: (radius, height, normal radius, normal height).
    profile = []
    for i in range(cap_rings + 1):
        a = -math.pi / 2 + (math.pi / 2) * i / cap_rings
        profile.append((0.5 * math.cos(a), -0.5 + 0.5 * math.sin(a), math.cos(a), math.sin(a)))
    for i in range(cap_rings + 1):
        a = (math.pi / 2) * i / cap_rings
        profile.append((0.5 * math.cos(a), 0.5 + 0.5 * math.sin(a), math.cos(a), math.sin(a)))
    for k, (r, y, nr, ny) in enumerate(profile):
        v = k / (len(profile) - 1)
        for j in range(segments + 1):
            u = j / segments
            theta = 2 * math.pi * u
            positions.append((r * math.cos(theta), y, r * math.sin(theta)))
            normals.append((nr * math.cos(theta), ny, nr * math.sin(theta)))
            uvs.append((u, v))
    for k in range(len(profile) - 1):
        for j in range(segments):
            a = k * (segments + 1) + j
            b = a + segments + 1
            indices += [a, b, a + 1, a + 1, b, b + 1]  # the rings go from the bottom up
    return positions, normals, uvs, indices


def box():
    """A cube of side 1 centred on its origin, with its own normals at each face."""
    positions, normals, uvs, indices = [], [], [], []
    faces = [((1, 0, 0), (0, 0, -1), (0, 1, 0)), ((-1, 0, 0), (0, 0, 1), (0, 1, 0)), ((0, 1, 0), (1, 0, 0), (0, 0, -1)),
             ((0, -1, 0), (1, 0, 0), (0, 0, 1)), ((0, 0, 1), (1, 0, 0), (0, 1, 0)), ((0, 0, -1), (-1, 0, 0), (0, 1, 0))]
    for n, right, up in faces:
        base = len(positions)
        for sx, sy, uv in ((-1, -1, (0, 0)), (1, -1, (1, 0)), (1, 1, (1, 1)), (-1, 1, (0, 1))):
            positions.append(tuple(0.5 * (n[i] + sx * right[i] + sy * up[i]) for i in range(3)))
            normals.append(n)
            uvs.append(uv)
        indices += [base, base + 1, base + 2, base, base + 2, base + 3]
    return positions, normals, uvs, indices


folder = sys.argv[1] if len(sys.argv) > 1 else "game/models/props"
write_glb(folder + "/capsule.glb", "capsule", *capsule())
write_glb(folder + "/box.glb", "box", *box())
