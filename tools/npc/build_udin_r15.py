import bpy, bmesh, math, sys, os, json
import numpy as np
from mathutils import Vector, Matrix, Euler

SP = "C:/Users/fahmi/AppData/Local/Temp/claude/9c89ebe92ac6801d/d6f38b50-ec3a-4dfa-a7f0-6721284cf8c0/scratchpad/"
OUT = "D:/Data Gina/File Roblox/Kampung Sandbox/assets/models/npc_pak_udin_r15/"
EXPORT = "--export" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)

# ---------------------------------------------------------------- atlas
N = 1024
CELL = {"face": (0, 0, 512, 512), "fb": (512, 0, 512, 512), "side": (0, 512, 512, 448)}
PAL = {"skin": 0, "hair": 1, "peci": 2, "pants": 3, "sole": 4, "strap": 5, "cuff": 6, "collar": 7, "shirt": 8, "ear": 9, "button": 10}
PAL_COL = {0: (0.78, 0.53, 0.36), 1: (0.07, 0.06, 0.06), 2: (0.09, 0.08, 0.08), 3: (0.17, 0.14, 0.12), 4: (0.24, 0.15, 0.10),
           5: (0.36, 0.22, 0.14), 6: (0.86, 0.80, 0.66), 7: (0.97, 0.93, 0.83), 8: (0.94, 0.89, 0.77), 9: (0.72, 0.47, 0.32),
           10: (0.42, 0.27, 0.17)}
SKIN = np.array(PAL_COL[0], np.float32)
img = np.zeros((N, N, 3), np.float32)
for i, c in PAL_COL.items():
    img[960:1024, 64*i:64*i+64] = c

def grid(x0, y0, w, h):
    Y, X = np.mgrid[y0:y0+h, x0:x0+w].astype(np.float32)
    return X, Y
def blend(box, mask, col, alpha=1.0):
    x0, y0, w, h = box
    reg = img[y0:y0+h, x0:x0+w]
    m = (mask*alpha)[..., None]
    reg[:] = reg*(1-m) + np.array(col, np.float32)*m
def aa(sd): return np.clip(0.5 - sd/1.3, 0, 1)
def ellipse(X, Y, cx, cy, rx, ry):
    return aa((np.sqrt(((X-cx)/rx)**2 + ((Y-cy)/ry)**2) - 1) * min(rx, ry))
def stroke(X, Y, pts, width):
    d = np.full(X.shape, 1e9, np.float32)
    for (ax, ay), (bx, by) in zip(pts[:-1], pts[1:]):
        vx, vy = bx-ax, by-ay; L2 = vx*vx+vy*vy+1e-9
        t = np.clip(((X-ax)*vx + (Y-ay)*vy)/L2, 0, 1)
        d = np.minimum(d, np.hypot(X-(ax+t*vx), Y-(ay+t*vy)))
    return aa(d - width/2)

# ---- shirt (batik) cells
CREAM = (0.94, 0.89, 0.77); MOTIF = (0.40, 0.26, 0.17)
def paint_shirt(box):
    x0, y0, w, h = box
    X, Y = grid(x0, y0, w, h)
    blend(box, np.ones_like(X), CREAM)
    sp = 44.0
    for row in range(-1, int(h/sp)+2):
        for col in range(-1, int(w/sp)+2):
            cx = x0 + col*sp + (sp/2 if row % 2 else 0); cy = y0 + row*sp*0.9
            xs, xe = int(max(cx-18, x0)), int(min(cx+18, x0+w)); ys, ye = int(max(cy-18, y0)), int(min(cy+18, y0+h))
            if xe <= xs or ye <= ys: continue
            gx, gy = np.mgrid[ys:ye, xs:xe].astype(np.float32)[::-1]
            dx, dy = gx-cx, gy-cy; r = np.hypot(dx, dy); th = np.arctan2(dy, dx)
            edge = 14*(0.42 + 0.58*np.abs(np.cos(4*th))**1.4)
            star = aa((r - edge)); hole = aa(r - 3.2)
            reg = img[ys:ye, xs:xe]
            m = (star*(1-hole))[..., None]
            reg[:] = reg*(1-m) + np.array(MOTIF, np.float32)*m
            # tiny dots between motifs
            for ox, oy in ((sp/2, 0), (-sp/2, 0), (0, sp*0.45)):
                dd = np.hypot(gx-(cx+ox), gy-(cy+oy))
                m2 = aa(dd - 2.6)[..., None]*0.75
                reg[:] = reg*(1-m2) + np.array(MOTIF, np.float32)*m2
paint_shirt(CELL["fb"]); paint_shirt(CELL["side"])
# placket + buttons on the front cell (shirt x=0 -> a=0.5)
bx0, by0, bw, bh = CELL["fb"]
X, Y = grid(bx0, by0, bw, bh)
cx = bx0 + 0.5*bw
def z_to_y(z): return by0 + (1 - z/5.12)*bh
blend(CELL["fb"], aa(np.maximum(np.abs(X-cx) - 7, np.abs(Y-(z_to_y(3.0)))-0.5*(z_to_y(2.0)-z_to_y(3.95)))), (0.97, 0.93, 0.84))
for sx in (-7.5, 7.5):
    blend(CELL["fb"], aa(np.maximum(np.abs(X-(cx+sx)) - 0.7, np.abs(Y-z_to_y(3.0))-0.5*(z_to_y(2.0)-z_to_y(3.95)))), (0.66, 0.58, 0.46), 0.9)
for z in (3.55, 3.15, 2.75, 2.35):
    cy = z_to_y(z)
    blend(CELL["fb"], ellipse(X, Y, cx, cy, 6, 6), PAL_COL[10])
    blend(CELL["fb"], ellipse(X, Y, cx-1.5, cy-1.5, 1.8, 1.8), (0.7, 0.55, 0.4))

# ---- face cell
fx0, fy0, fw, fh = CELL["face"]
X, Y = grid(fx0, fy0, fw, fh)
blend(CELL["face"], np.ones_like(X), PAL_COL[0])
def fa(a): return fx0 + a*fw
def fb(b): return fy0 + (1-b)*fh
# soft cheek blush + chin shade
blend(CELL["face"], ellipse(X, Y, fa(0.2), fb(0.37), 62, 34), (0.86, 0.45, 0.35), 0.28)
blend(CELL["face"], ellipse(X, Y, fa(0.8), fb(0.37), 62, 34), (0.86, 0.45, 0.35), 0.28)
blend(CELL["face"], ellipse(X, Y, fa(0.5), fb(0.1), 170, 40), (0.55, 0.34, 0.22), 0.25)
# hair (above hairline + sideburns)
hair = np.clip((Y - (fb(0.80) + 6*np.sin((X-fx0)/fw*18)))*-1, 0, 1)
hair = aa(Y - (fb(0.80) + 6*np.sin((X-fx0)/fw*18)))
blend(CELL["face"], hair, PAL_COL[1])
blend(CELL["face"], aa(np.maximum(X - (fa(0.1)), -1) ) * 0, PAL_COL[1])
blend(CELL["face"], aa(np.maximum(fa(0.085) - X, fb(0.58) - Y)*-1)*0 + aa(np.maximum(X - fa(0.085), Y - fb(0.58)))*0, PAL_COL[1])
# sideburns as two strokes
blend(CELL["face"], stroke(X, Y, [(fa(0.075), fb(0.80)), (fa(0.085), fb(0.56))], 16), PAL_COL[1])
blend(CELL["face"], stroke(X, Y, [(fa(0.925), fb(0.80)), (fa(0.915), fb(0.56))], 16), PAL_COL[1])
# eyes
for sx in (0.33, 0.67):
    ex, ey = fa(sx), fb(0.545)
    blend(CELL["face"], ellipse(X, Y, ex, ey+1, 52, 34), (0.35, 0.22, 0.16), 0.55)       # socket shade
    blend(CELL["face"], ellipse(X, Y, ex, ey, 49, 31), (0.97, 0.95, 0.92))               # white
    ix = ex + (4 if sx < 0.5 else -4)
    blend(CELL["face"], ellipse(X, Y, ix, ey+1, 28, 28), (0.30, 0.18, 0.11))             # iris
    blend(CELL["face"], ellipse(X, Y, ix, ey+1, 15, 15), (0.04, 0.03, 0.03))             # pupil
    blend(CELL["face"], ellipse(X, Y, ix+8, ey-8, 6, 6), (1, 1, 1))                      # highlight
    top = [(ex+49*math.cos(t), ey-31*math.sin(t)) for t in np.linspace(math.radians(10), math.radians(170), 14)]
    blend(CELL["face"], stroke(X, Y, top, 6), (0.08, 0.05, 0.04))                         # upper lid
    low = [(ex+46*math.cos(t), ey+29*math.sin(t)) for t in np.linspace(math.radians(25), math.radians(155), 10)]
    blend(CELL["face"], stroke(X, Y, low, 2.5), (0.50, 0.32, 0.24), 0.6)
# eyebrows
for s in (1, -1):
    pts = [(fa(0.5 - s*0.30), fb(0.655)), (fa(0.5 - s*0.22), fb(0.690)), (fa(0.5 - s*0.14), fb(0.693)), (fa(0.5 - s*0.07), fb(0.672))]
    blend(CELL["face"], stroke(X, Y, pts, 17), (0.05, 0.04, 0.04))
# nose shade
blend(CELL["face"], ellipse(X, Y, fa(0.5), fb(0.405), 38, 16), (0.50, 0.30, 0.20), 0.30)
for s in (-1, 1):
    blend(CELL["face"], ellipse(X, Y, fa(0.5 + s*0.04), fb(0.395), 6, 4.5), (0.25, 0.13, 0.09), 0.55)
blend(CELL["face"], stroke(X, Y, [(fa(0.5), fb(0.54)), (fa(0.5), fb(0.45))], 5), (0.92, 0.66, 0.50), 0.35)
# moustache + smile
blend(CELL["face"], stroke(X, Y, [(fa(0.35), fb(0.29)), (fa(0.43), fb(0.325)), (fa(0.5), fb(0.318)), (fa(0.57), fb(0.325)), (fa(0.65), fb(0.29))], 13), (0.05, 0.04, 0.04))
blend(CELL["face"], stroke(X, Y, [(fa(0.42), fb(0.235)), (fa(0.47), fb(0.218)), (fa(0.53), fb(0.218)), (fa(0.58), fb(0.235))], 9), (0.42, 0.20, 0.16))
blend(CELL["face"], ellipse(X, Y, fa(0.5), fb(0.198), 24, 7), (0.74, 0.44, 0.34), 0.55)
# keep a flat-skin border so neighbouring palette skin matches
bord = np.ones_like(X)
bord[10:-10, 10:-10] = 0
blend(CELL["face"], bord, PAL_COL[0], 0.0)

arr = np.flipud(img)
rgba = np.concatenate([arr, np.ones((N, N, 1), np.float32)], axis=2).reshape(-1)
im = bpy.data.images.new("udin_atlas", N, N, alpha=False)
im.pixels = rgba.tolist()
im.filepath_raw = SP + "udin_atlas.png"; im.file_format = 'PNG'; im.save()
im.pack()
mat = bpy.data.materials.new("udin"); mat.use_nodes = True
nt = mat.node_tree; tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = im; tex.interpolation = 'Linear'
bsdf = nt.nodes["Principled BSDF"]; nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"]); bsdf.inputs["Roughness"].default_value = 0.9

# ---------------------------------------------------------------- geometry
def uvpal(i): return ((64*i+32)/N, 1 - 992/N)
def uvcell(name, a, b):
    x0, y0, w, h = CELL[name]; a = min(max(a, 0.01), 0.99); b = min(max(b, 0.01), 0.99)
    return ((x0 + a*w)/N, 1 - (y0 + (1-b)*h)/N)

def box(bm, center, size, r, n, deform=None, rotz=0.0):
    before = set(bm.faces)
    bmesh.ops.create_cube(bm, size=1.0)
    edges = [e for e in bm.edges if all(f not in before for f in e.link_faces)]
    bmesh.ops.subdivide_edges(bm, edges=edges, cuts=n, use_grid_fill=True)
    newf = [f for f in bm.faces if f not in before]
    verts = {v for f in newf for v in f.verts}
    h = Vector(size)/2
    for v in verts:
        p = Vector((v.co.x*size[0], v.co.y*size[1], v.co.z*size[2]))
        q = Vector((max(-(h.x-r), min(h.x-r, p.x)), max(-(h.y-r), min(h.y-r, p.y)), max(-(h.z-r), min(h.z-r, p.z))))
        d = p - q
        if d.length > 1e-6: p = q + d.normalized()*r
        if rotz: p = Matrix.Rotation(rotz, 3, 'Z') @ p
        p = p + Vector(center)
        if deform: p = deform(p)
        v.co = p
    return newf

def cone(bm, center, r1, r2, depth, seg, sy=1.0):
    before = set(bm.faces)
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=depth)
    newf = [f for f in bm.faces if f not in before]
    for v in {v for f in newf for v in f.verts}:
        v.co = Vector((v.co.x, v.co.y*sy, v.co.z)) + Vector(center)
    return newf

def sm(t): t = max(0.0, min(1.0, t)); return t*t*(3-2*t)

parts = {}
tags = {}   # part -> {face_index_key: mode}
def new_part(name):
    bm = bmesh.new(); parts[name] = bm; tags[name] = {}; return bm
def tag(name, faces, mode):
    for f in faces: tags[name][f] = mode

# R15 rest joints (Left = -X, front = -Y)
J = {"LowerTorso": (0, 0, 2.0), "UpperTorso": (0, 0, 2.4), "Head": (0, 0, 4.0)}
for s, sx in (("Left", -1), ("Right", 1)):
    J[s+"UpperArm"] = (1.0*sx, 0, 3.763); J[s+"LowerArm"] = (1.5*sx, 0, 3.035); J[s+"Hand"] = (1.5*sx, 0, 2.275)
    J[s+"UpperLeg"] = (0.5*sx, 0, 2.0); J[s+"LowerLeg"] = (0.5*sx, 0, 1.178); J[s+"Foot"] = (0.5*sx, 0, 0.252)

# Head
b = new_part("Head")
def head_def(p):
    p = Vector(p); k = sm((4.5 - p.z)/0.5); p.x *= 1 - 0.09*k; return p
tag("Head", box(b, (0, 0, 4.6), (1.15, 1.05, 1.2), 0.38, 5, head_def), ("head",))
tag("Head", box(b, (0.6, 0.02, 4.55), (0.12, 0.2, 0.28), 0.05, 2), ("pal", 0))
tag("Head", box(b, (-0.6, 0.02, 4.55), (0.12, 0.2, 0.28), 0.05, 2), ("pal", 0))
tag("Head", box(b, (0, -0.56, 4.46), (0.17, 0.2, 0.22), 0.07, 2), ("pal", 0))
tag("Head", box(b, (0, 0, 5.06), (1.22, 1.1, 0.48), 0.22, 3), ("pal", 2))

# UpperTorso (belly bulges forward)
def ut_def(p):
    p = Vector(p)
    if p.y < 0: p.y *= 1 + 0.34*sm((3.5 - p.z)/1.0) * (1 - min(1, abs(p.x)/1.4)**2*0.6)
    p.x *= 1 - 0.10*sm((p.z - 3.5)/0.5)
    return p
b = new_part("UpperTorso")
tag("UpperTorso", box(b, (0, 0, 3.2), (2.0, 1.0, 1.6), 0.38, 5, ut_def), ("shirt", None))
for s in (-1, 1):
    tag("UpperTorso", box(b, (0.2*s, -0.45, 3.93), (0.3, 0.08, 0.24), 0.03, 1, rotz=-0.5*s), ("pal", 7))

# LowerTorso
def lt_def(p):
    p = Vector(p)
    if p.y < 0: p.y *= 1.32
    return p
b = new_part("LowerTorso")
tag("LowerTorso", box(b, (0, 0, 2.2), (2.0, 1.0, 0.44), 0.2, 3, lt_def), ("shirt", None))

# Arms / legs
for s, sx in (("Left", -1), ("Right", 1)):
    b = new_part(s+"UpperArm"); tag(s+"UpperArm", box(b, (1.5*sx, 0, 3.38), (1.0, 0.92, 0.88), 0.2, 3), ("shirt", None))
    b = new_part(s+"LowerArm"); tag(s+"LowerArm", box(b, (1.5*sx, 0, 2.66), (0.94, 0.88, 0.9), 0.17, 3), ("shirt", 2.5))
    b = new_part(s+"Hand"); tag(s+"Hand", box(b, (1.5*sx, 0, 2.08), (0.78, 0.7, 0.52), 0.2, 2), ("pal", 0))
    b = new_part(s+"UpperLeg"); tag(s+"UpperLeg", box(b, (0.5*sx, 0, 1.58), (0.98, 0.95, 0.96), 0.2, 3), ("pal", 3))
    def ll_def(p, sx=sx):
        p = Vector(p); k = sm((0.9 - p.z)/0.7); p.x = 0.5*sx + (p.x - 0.5*sx)*(1 - 0.12*k); return p
    b = new_part(s+"LowerLeg"); tag(s+"LowerLeg", box(b, (0.5*sx, 0, 0.72), (0.9, 0.88, 1.04), 0.17, 3, ll_def), ("pal", 3))
    b = new_part(s+"Foot")
    tag(s+"Foot", box(b, (0.5*sx, -0.2, 0.06), (0.86, 1.3, 0.12), 0.05, 2), ("pal", 4))
    tag(s+"Foot", box(b, (0.5*sx, -0.2, 0.17), (0.7, 1.12, 0.2), 0.08, 2), ("pal", 0))
    tag(s+"Foot", box(b, (0.5*sx, -0.12, 0.2), (0.76, 0.3, 0.24), 0.07, 2), ("pal", 5))

# ---------------------------------------------------------------- uv + objects
objs = {}
for name, bm in parts.items():
    uvl = bm.loops.layers.uv.new("UVMap")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        mode = tags[name].get(f, ("pal", 0))
        n = f.normal; c = f.calc_center_median()
        ax = max(range(3), key=lambda i: abs(n[i]))
        for l in f.loops:
            p = l.vert.co
            if mode[0] == "pal": uv = uvpal(mode[1])
            elif mode[0] == "shirt":
                if mode[1] is not None and c.z < mode[1]: uv = uvpal(6)
                elif ax == 1: uv = uvcell("fb", (p.x+2.56)/5.12, p.z/5.12)
                elif ax == 0: uv = uvcell("side", (p.y+2.56)/5.12, p.z/4.4)
                else: uv = uvcell("side", (p.x+2.56)/5.12, (p.y+2.2)/4.4)
            else:   # head
                if ax == 1 and n.y < 0: uv = uvcell("face", (p.x+0.575)/1.15, (p.z-4.0)/1.2)
                else:
                    rel = (c.z-4.0)/1.2
                    uv = uvpal(1 if (rel > 0.74 and not (ax == 2 and n.z < 0)) else 0)
            l[uvl].uv = uv
        f.smooth = True
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    me.materials.append(mat)
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    me.transform(Matrix.Translation(-Vector(J[name]))); o.location = J[name]
    objs[name] = o
bpy.context.view_layer.update()

PARENT = {"LowerTorso": None, "UpperTorso": "LowerTorso", "Head": "UpperTorso"}
for s in ("Left", "Right"):
    PARENT.update({s+"UpperArm": "UpperTorso", s+"LowerArm": s+"UpperArm", s+"Hand": s+"LowerArm", s+"UpperLeg": "LowerTorso", s+"LowerLeg": s+"UpperLeg", s+"Foot": s+"LowerLeg"})
pose = {}
def rot(n, ax, deg):
    e = list(pose.get(n, (0, 0, 0))); e[ax] = math.radians(deg); pose[n] = tuple(e)
def apply_pose():
    done = {}
    def W(n):
        if n in done: return done[n]
        p = PARENT[n]; R = Matrix.LocRotScale(None, Euler(pose.get(n, (0, 0, 0))), None)
        done[n] = Matrix.Translation(Vector(J[n]))@R if p is None else W(p)@Matrix.Translation(Vector(J[n])-Vector(J[p]))@R
        return done[n]
    for n, o in objs.items(): o.matrix_world = W(n)
    bpy.context.view_layer.update()

sc = bpy.context.scene
sc.view_settings.view_transform = 'Standard'; sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'TEXTURE'
sc.render.resolution_x = 520; sc.render.resolution_y = 640
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'
def shoot(prefix, scale=6.2, center=(0, 0, 2.6), views=("front", "side")):
    cam.data.ortho_scale = scale
    for nm, loc, rt in [("front", (0, -12, 0), (90, 0, 0)), ("side", (12, 0, 0), (90, 0, 90)), ("back", (0, 12, 0), (90, 0, 180)),
                        ("q", (8.5, -8.5, 6), (65, 0, 45))]:
        if nm not in views: continue
        cam.location = (loc[0]+center[0], loc[1]+center[1], loc[2]+center[2]); cam.rotation_euler = [math.radians(a) for a in rt]
        sc.render.filepath = SP + f"u_{prefix}_{nm}.png"; bpy.ops.render.render(write_still=True)
shoot("rest", views=("front", "side", "back", "q"))
shoot("face", scale=2.2, center=(0, 0, 4.7), views=("front",))
rot("LeftUpperArm", 0, -35); rot("RightUpperArm", 0, 35); rot("LeftLowerArm", 0, -40); rot("RightLowerArm", 0, -30)
rot("LeftUpperLeg", 0, 30); rot("RightUpperLeg", 0, -30); rot("LeftLowerLeg", 0, -20); rot("Head", 2, 20)
apply_pose(); shoot("walk", views=("front", "side"))
pose.clear(); rot("RightUpperArm", 1, -80); rot("LeftUpperArm", 1, 80); rot("RightLowerArm", 0, 70); rot("LeftLowerArm", 0, -70)
rot("LeftUpperLeg", 0, -70); rot("LeftLowerLeg", 0, 80); rot("RightUpperLeg", 0, 40); rot("Head", 0, -20)
apply_pose(); shoot("hard", views=("front", "side"))
pose.clear(); apply_pose()

tot = 0
for n, o in objs.items():
    o.data.calc_loop_triangles(); k = len(o.data.loop_triangles); tot += k; print("PART", n, k)
print("TOTAL TRIS", tot)
json.dump({n: list(J[n]) for n in J}, open(SP + "joints_r15.json", "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=SP + "udin_built.blend")
if EXPORT:
    os.makedirs(OUT, exist_ok=True)
    for n, o in objs.items():
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.export_scene.gltf(filepath=OUT + n + ".glb", use_selection=True, export_format='GLB')
    print("EXPORTED")
