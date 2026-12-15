"""Small mesh kit for the TRS-80 Model I line art: boxes, cylinders, flat ribbons,
placement transforms, STL in and out. Units are millimetres, Z up, the viewer of a
front view at -Y (stl2png.py's azim 0)."""
import struct

import numpy as np


def save_stl(path, tris):
    tris = np.asarray(tris, dtype=np.float32).reshape(-1, 3, 3)
    with open(path, "wb") as f:
        f.write(b"\0" * 80)
        f.write(struct.pack("<I", len(tris)))
        for t in tris:
            n = np.cross(t[1] - t[0], t[2] - t[0])
            ln = np.linalg.norm(n)
            if ln > 1e-12:
                n = n / ln
            f.write(struct.pack("<3f", *n))
            f.write(t.astype("<f4").tobytes())
            f.write(b"\0\0")


def load_stl(path):
    with open(path, "rb") as f:
        data = f.read()
    if data[:5] == b"solid" and b"facet" in data[:4000]:
        verts = [[float(v) for v in line.split()[1:4]]
                 for line in data.decode("ascii", "ignore").splitlines()
                 if line.strip().startswith("vertex")]
        return np.array(verts, dtype=np.float64).reshape(-1, 3, 3)
    n = struct.unpack("<I", data[80:84])[0]
    raw = np.frombuffer(data[84:84 + n * 50], dtype=np.uint8).reshape(n, 50)
    return raw[:, 12:48].copy().view("<f4").reshape(n, 3, 3).astype(np.float64)


def quad(p0, p1, p2, p3):
    p0, p1, p2, p3 = (np.array(p, float) for p in (p0, p1, p2, p3))
    return [[p0, p1, p2], [p0, p2, p3]]


def box(x0, x1, y0, y1, z0, z1):
    c = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
         (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
    f = []
    f += quad(c[0], c[3], c[2], c[1])
    f += quad(c[4], c[5], c[6], c[7])
    f += quad(c[0], c[1], c[5], c[4])
    f += quad(c[3], c[7], c[6], c[2])
    f += quad(c[1], c[2], c[6], c[5])
    f += quad(c[0], c[4], c[7], c[3])
    return f


def cyl(c0, c1, r, seg=28):
    """Closed cylinder from point c0 to point c1."""
    c0, c1 = np.asarray(c0, float), np.asarray(c1, float)
    ax = c1 - c0
    ln = np.linalg.norm(ax)
    ax = ax / ln
    ref = np.array([0, 0, 1.0]) if abs(ax[2]) < 0.9 else np.array([1.0, 0, 0])
    u = np.cross(ax, ref)
    u /= np.linalg.norm(u)
    v = np.cross(ax, u)
    f = []
    for i in range(seg):
        a0, a1 = 2 * np.pi * i / seg, 2 * np.pi * (i + 1) / seg
        p0 = c0 + r * (np.cos(a0) * u + np.sin(a0) * v)
        p1 = c0 + r * (np.cos(a1) * u + np.sin(a1) * v)
        q0, q1 = p0 + ln * ax, p1 + ln * ax
        f += [[p0, p1, q1], [p0, q1, q0], [c0, p1, p0], [c1, q0, q1]]
    return f


def dome(c, r, seg=20, rings=6):
    """Hemisphere, +Z, on centre c."""
    c = np.asarray(c, float)
    f = []
    for j in range(rings):
        t0, t1 = (np.pi / 2) * j / rings, (np.pi / 2) * (j + 1) / rings
        for i in range(seg):
            a0, a1 = 2 * np.pi * i / seg, 2 * np.pi * (i + 1) / seg

            def pt(t, a):
                return c + r * np.array([np.cos(t) * np.cos(a), np.cos(t) * np.sin(a), np.sin(t)])
            f.append([pt(t0, a0), pt(t0, a1), pt(t1, a1)])
            if j < rings - 1:
                f.append([pt(t0, a0), pt(t1, a1), pt(t1, a0)])
    return f


def prism_x(x0, x1, profile):
    """A solid extruded along X from a closed (y, z) polygon, convex or star-shaped
    about its centroid (good enough for wedges and lips), its faces wound outward."""
    pts = [np.array(p, float) for p in profile]
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1]))
    if area < 0:                      # wind it counter-clockwise: faces point outward
        pts = pts[::-1]
    cy = sum(p[0] for p in pts) / len(pts)
    cz = sum(p[1] for p in pts) / len(pts)
    f = []
    n = len(pts)
    for i in range(n):
        (y0, z0), (y1, z1) = pts[i], pts[(i + 1) % n]
        f += quad((x0, y0, z0), (x0, y1, z1), (x1, y1, z1), (x1, y0, z0))
        f.append([np.array([x0, cy, cz]), np.array([x0, y1, z1]), np.array([x0, y0, z0])])
        f.append([np.array([x1, cy, cz]), np.array([x1, y0, z0]), np.array([x1, y1, z1])])
    return f


def ribbon(path, x0, x1, thick=1.0, steps=6):
    """A flat strip whose width runs along X (x0..x1) and whose centre line follows
    `path`, a list of (y, z) points, rounded at its corners by `steps` subdivisions
    (Chaikin). Bends happen about the X axis only, as a flat ribbon bends."""
    pts = [np.array(p, float) for p in path]
    for _ in range(steps):
        out = [pts[0]]
        for a, b in zip(pts[:-1], pts[1:]):
            out += [0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b]
        out.append(pts[-1])
        pts = out
    pts = np.array(pts)
    tang = np.gradient(pts, axis=0)
    tang /= np.linalg.norm(tang, axis=1)[:, None]
    nrm = np.stack([-tang[:, 1], tang[:, 0]], axis=1)
    top = pts + nrm * thick / 2
    bot = pts - nrm * thick / 2
    f = []

    def P(x, yz):
        return (x, yz[0], yz[1])
    for i in range(len(pts) - 1):
        f += quad(P(x0, top[i]), P(x1, top[i]), P(x1, top[i + 1]), P(x0, top[i + 1]))
        f += quad(P(x0, bot[i]), P(x0, bot[i + 1]), P(x1, bot[i + 1]), P(x1, bot[i]))
        f += quad(P(x0, top[i]), P(x0, top[i + 1]), P(x0, bot[i + 1]), P(x0, bot[i]))
        f += quad(P(x1, top[i]), P(x1, bot[i]), P(x1, bot[i + 1]), P(x1, top[i + 1]))
    for i in (0, len(pts) - 1):
        f += quad(P(x0, top[i]), P(x0, bot[i]), P(x1, bot[i]), P(x1, top[i]))
    return f


def place(tris, rot_deg=0.0, offset=(0, 0, 0)):
    """Rotate about Z by rot_deg (counter-clockwise seen from above), then move."""
    t = np.asarray(tris, float).reshape(-1, 3)
    a = np.radians(rot_deg)
    r = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
    return (t @ r.T + np.asarray(offset, float)).reshape(-1, 3, 3)
