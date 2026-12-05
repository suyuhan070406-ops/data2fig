# Generates a SYNTHETIC test fixture for byod_microscopy_plate (not data).
import sys, numpy as np, tifffile
from PIL import Image
out = sys.argv[1]
rng = np.random.default_rng(2212)
H, W = 384, 512
yy, xx = np.mgrid[0:H, 0:W].astype(float)
cells = [(120, 110, 38, 30, 0.3), (330, 140, 42, 34, -0.5), (240, 280, 36, 40, 1.0), (420, 290, 34, 28, 0.2)]
nuc = np.zeros((H, W)); fil = np.zeros((H, W)); pun = np.zeros((H, W))
for cx, cy, a, b, th in cells:
    c, s = np.cos(th), np.sin(th)
    u = ((xx - cx) * c + (yy - cy) * s) / a; v = (-(xx - cx) * s + (yy - cy) * c) / b
    r2 = u**2 + v**2
    nuc += np.exp(-r2 * 1.6) * (r2 < 1.4)
    ring = np.exp(-((np.sqrt(r2) - 1.9) ** 2) / 0.05)          # cortex-like ring
    fil += ring
    for k in range(10):                                            # straight "filaments"
        ang = rng.uniform(0, np.pi); off = rng.uniform(-1.5, 1.5)
        d = np.abs((xx - cx) * np.cos(ang) + (yy - cy) * np.sin(ang) - off * a)
        fil += 0.5 * np.exp(-d**2 / 2.0) * (r2 < 4.0)
    for k in range(25):                                            # puncta
        px, py = cx + rng.normal(0, a * 0.9), cy + rng.normal(0, b * 0.9)
        pun += np.exp(-((xx - px)**2 + (yy - py)**2) / 6.0)
def to16(img, bg, peak):
    x = bg + peak * img / img.max()
    x = rng.poisson(x).astype(float) + rng.normal(0, 30, x.shape)
    return np.clip(np.round(x), 0, 65535).astype(np.uint16)
n16, f16, p16 = to16(nuc, 300, 18000), to16(fil, 500, 12000), to16(pun, 200, 9000)
Image.fromarray(n16).save(f"{out}/test_nuclei.png"); Image.fromarray(f16).save(f"{out}/test_filaments.png")
Image.fromarray(p16).save(f"{out}/test_puncta.png")
to8 = lambda a: np.round(255 * (a.astype(float) - a.min()) / (a.max() - a.min())).astype(np.uint8)
rgb = np.dstack([to8(n16), to8(f16), np.zeros((H, W), np.uint8)])
Image.fromarray(rgb, "RGB").save(f"{out}/test_rgb_two_channels.png")
tifffile.imwrite(f"{out}/test_stack.tif", np.stack([n16, f16]))
print("ok", n16.dtype, n16.min(), n16.max(), f16.min(), f16.max(), p16.min(), p16.max())
