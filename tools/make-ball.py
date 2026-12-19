#!/usr/bin/env python3
"""Writes game/models/props/ball.glb: a UV sphere of radius 0.5 with one plain material (the demo's own, public domain: CC0).

The balls the player throws use it, each with a material from game/materials/ that replaces the plain one.
"""
import json, math, struct, sys

rings, segments = 32, 48
positions, normals, uvs, indices = [], [], [], []
for i in range(rings + 1):
    v = i / rings
    phi = math.pi * v
    for j in range(segments + 1):
        u = j / segments
        theta = 2 * math.pi * u
        n = (math.sin(phi) * math.cos(theta), math.cos(phi), math.sin(phi) * math.sin(theta))
        normals.append(n)
        positions.append(tuple(0.5 * c for c in n))
        uvs.append((u, v))
for i in range(rings):
    for j in range(segments):
        a = i * (segments + 1) + j
        b = a + segments + 1
        indices += [a, a + 1, b, a + 1, b + 1, b]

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
gltf = {
    "asset": {"version": "2.0", "generator": "tools/make-ball.py"},
    "scene": 0,
    "scenes": [{"nodes": [0]}],
    "nodes": [{"mesh": 0, "name": "ball"}],
    "meshes": [{"name": "ball", "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
    "materials": [{"name": "plain", "pbrMetallicRoughness": {"baseColorFactor": [0.8, 0.8, 0.8, 1], "metallicFactor": 0, "roughnessFactor": 0.5}}],
    "accessors": [
        {"bufferView": 0, "componentType": 5126, "count": count, "type": "VEC3", "min": [-0.5] * 3, "max": [0.5] * 3},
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
path = sys.argv[1] if len(sys.argv) > 1 else "game/models/props/ball.glb"
open(path, "wb").write(out)
print(path, len(out), "bytes")
