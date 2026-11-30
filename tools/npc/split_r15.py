import bpy, bmesh, math, sys, json, os
SP = "C:/Users/fahmi/AppData/Local/Temp/claude/9c89ebe92ac6801d/d6f38b50-ec3a-4dfa-a7f0-6721284cf8c0/scratchpad/"
sys.path.insert(0, SP)
from orient import load_oriented
from mathutils import Vector, Matrix, Euler

TARGET = float(sys.argv[sys.argv.index("--")+1]) if "--" in sys.argv else 1800
OV = float(sys.argv[sys.argv.index("--")+2]) if "--" in sys.argv and len(sys.argv) > sys.argv.index("--")+2 else 0.14
EXPORT = "--export" in sys.argv

ob = load_oriented()
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
Z_NECK, Z_WAIST_TOP, Z_HIP, Z_KNEE, Z_ANK = 3.85, 2.55, 1.6, 0.8, 0.3
Z_ELB, Z_WRIST = 2.8, 2.05
def arm_edge(z):
    return 0.88 if z <= 2.9 else max(0.60, 0.88-(z-2.9)*0.40)
def classify(c):
    x, z = c.x, c.z
    side = "Left" if x < 0 else "Right"
    if z >= Z_NECK: return "Head"
    if z < Z_HIP:
        if z < Z_ANK: return side+"Foot"
        if z < Z_KNEE: return side+"LowerLeg"
        return side+"UpperLeg"
    if abs(x) > arm_edge(z) and z < 3.7:
        if z < Z_WRIST: return side+"Hand"
        if z < Z_ELB: return side+"LowerArm"
        return side+"UpperArm"
    return "LowerTorso" if z < Z_WAIST_TOP else "UpperTorso"

PARENT = {"LowerTorso": None, "UpperTorso": "LowerTorso", "Head": "UpperTorso"}
for s in ("Left", "Right"):
    PARENT.update({s+"UpperArm": "UpperTorso", s+"LowerArm": s+"UpperArm", s+"Hand": s+"LowerArm",
                   s+"UpperLeg": "LowerTorso", s+"LowerLeg": s+"UpperLeg", s+"Foot": s+"LowerLeg"})

def near_boundary(c, n):
    """True if a face primary to part n lies within OV of the plane shared with its parent (parent extends over it)."""
    x, z = c.x, c.z
    if n == "Head": return z - Z_NECK <= 0.06
    if n == "UpperTorso": return z - Z_WAIST_TOP <= OV
    if n.endswith("UpperArm"): return abs(x) - arm_edge(z) <= OV
    if n.endswith("LowerArm"): return Z_ELB - z <= OV
    if n.endswith("Hand"): return Z_WRIST - z <= OV
    if n.endswith("UpperLeg"): return Z_HIP - z <= OV
    if n.endswith("LowerLeg"): return Z_KNEE - z <= OV
    if n.endswith("Foot"): return Z_ANK - z <= OV
    return False

me = ob.data
bm = bmesh.new(); bm.from_mesh(me)
print('verts before weld', len(bm.verts))
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
print('verts after weld', len(bm.verts))
def cut(co, no):
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=co, plane_no=no)
for z in (Z_NECK, Z_WAIST_TOP, Z_HIP, Z_KNEE, Z_ANK, Z_ELB, Z_WRIST, 3.7,
          Z_NECK+0.06, Z_WAIST_TOP+OV, Z_HIP-OV, Z_KNEE-OV, Z_ANK-OV, Z_ELB-OV, Z_WRIST-OV):
    cut((0, 0, z), (0, 0, 1))
cut((0, 0, 0), (1, 0, 0))
for sx in (-1, 1):
    for off in (0.0, OV):
        cut(((0.88+off)*sx, 0, 2.9), (1, 0, 0))
        cut(((0.88+off)*sx, 0, 2.9), (0.8*sx, 0, 0.28))
bm.faces.ensure_lookup_table()
membership = {}
names = set()
for f in bm.faces:
    c = f.calc_center_median(); n = classify(c)
    lst = [n]
    if near_boundary(c, n) and PARENT[n]: lst.append(PARENT[n])
    membership[f.index] = lst; names.update(lst)
bm.to_mesh(me); bm.free(); me.update()

PART_TRIS = {"Head": 850, "UpperTorso": 650, "LowerTorso": 420, "UpperArm": 220, "LowerArm": 240, "Hand": 170,
             "UpperLeg": 160, "LowerLeg": 150, "Foot": 200}
def part_target(n):
    for k in ("UpperTorso", "LowerTorso", "Head", "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot"):
        if n.endswith(k): return PART_TRIS[k]
SHRINK = 0.02
import numpy as np
_img = next(i for i in bpy.data.images if i.size[0] > 0)
_W, _H = _img.size
_px = np.array(_img.pixels[:], dtype=np.float32).reshape(_H, _W, 4)[:, :, :3]
def tex(uv):
    x = min(_W-1, max(0, int(uv[0]*(_W-1)))); y = min(_H-1, max(0, int(uv[1]*(_H-1))))
    return _px[y, x]
parts = {}
for n in sorted(names):
    o = ob.copy(); o.data = ob.data.copy(); o.name = n; bpy.context.scene.collection.objects.link(o)
    b = bmesh.new(); b.from_mesh(o.data); b.faces.ensure_lookup_table()
    drop = [f for f in b.faces if n not in membership[f.index]]
    ext_faces = [f for f in b.faces if n in membership[f.index] and membership[f.index][0] != n]
    prim_verts = set(v for f in b.faces if membership[f.index][0] == n for v in f.verts)
    bmesh.ops.delete(b, geom=drop, context='FACES')
    b.normal_update()
    # pull extension-only vertices slightly inward so the neighbour's own skin wins at rest
    for f in ext_faces:
        for v in f.verts:
            if v.is_valid and v not in prim_verts: v.tag = True
    for v in b.verts:
        if v.tag: v.co -= v.normal*SHRINK
    bmesh.ops.delete(b, geom=[v for v in b.verts if not v.link_faces], context='VERTS')
    uvl = b.loops.layers.uv.active
    old = set(b.faces)
    bnd = [e for e in b.edges if len(e.link_faces) == 1]
    res = bmesh.ops.holes_fill(b, edges=bnd, sides=4000)
    newf = res["faces"]
    for f in newf:
        cand = []
        for v in f.verts:
            for l in v.link_loops:
                if l.face in old: cand.append(l[uvl].uv.copy()); break
        if not cand:
            uv = Vector((0.5, 0.5))
        else:
            cols = [tex(u) for u in cand]; mean = sum(cols)/len(cols)
            uv = cand[int(np.argmin([np.linalg.norm(c-mean) for c in cols]))]
        for l in f.loops: l[uvl].uv = uv
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    left = len([e for e in b.edges if len(e.link_faces) != 2])
    b.to_mesh(o.data); b.free(); o.data.update()
    n0 = len(o.data.polygons)
    bpy.context.view_layer.objects.active = o
    md = o.modifiers.new("dec", "DECIMATE"); md.ratio = min(1.0, part_target(n)/max(1, len(o.data.loop_triangles) or n0*1.0))
    o.data.calc_loop_triangles(); md.ratio = min(1.0, part_target(n)/len(o.data.loop_triangles))
    bpy.ops.object.modifier_apply(modifier="dec")
    parts[n] = o
    o.data.calc_loop_triangles()
    print("PART", n, "from", n0, "->", len(o.data.loop_triangles), "tris; cap faces", len(newf), "open edges", left)
bpy.data.objects.remove(ob)

def centroid(n, lo=None, hi=None):
    vs = [v.co for v in parts[n].data.vertices if (lo is None or v.co.z >= lo) and (hi is None or v.co.z < hi)]
    return sum(vs, Vector())/len(vs)
joints = {"LowerTorso": Vector((0, 0, Z_HIP)), "UpperTorso": Vector((0, 0, Z_WAIST_TOP-0.2)), "Head": Vector((0, 0, Z_NECK))}
for s in ("Left", "Right"):
    sh = centroid(s+"UpperArm", 3.0, 3.7); el = centroid(s+"UpperArm", Z_ELB, Z_ELB+0.25); wr = centroid(s+"LowerArm", Z_WRIST, Z_WRIST+0.25)
    joints[s+"UpperArm"] = Vector((sh.x, sh.y, 3.45)); joints[s+"LowerArm"] = Vector((el.x, el.y, Z_ELB)); joints[s+"Hand"] = Vector((wr.x, wr.y, Z_WRIST))
    hp = centroid(s+"UpperLeg", Z_KNEE, Z_KNEE+0.3); kn = centroid(s+"LowerLeg", Z_KNEE-0.25, Z_KNEE); an = centroid(s+"Foot", Z_ANK-0.15, Z_ANK)
    joints[s+"UpperLeg"] = Vector((hp.x, hp.y, Z_HIP)); joints[s+"LowerLeg"] = Vector((kn.x, kn.y, Z_KNEE)); joints[s+"Foot"] = Vector((an.x, an.y, Z_ANK))
for n, o in parts.items():
    o.data.transform(Matrix.Translation(-joints[n])); o.location = joints[n]
bpy.context.view_layer.update()
json.dump({n: [round(c, 4) for c in joints[n]] for n in joints}, open(SP+"joints.json", "w"), indent=1)

sc = bpy.context.scene
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'TEXTURE'
sc.render.resolution_x = 520; sc.render.resolution_y = 620
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'
def views(prefix, scale=5.6, center=(0, 0, 2.5), which=("front", "side")):
    cam.data.ortho_scale = scale
    for name, loc, rot in [("front", (0, -10, 0), (90, 0, 0)), ("side", (10, 0, 0), (90, 0, 90)), ("back", (0, 10, 0), (90, 0, 180))]:
        if name not in which: continue
        cam.location = (loc[0]+center[0], loc[1]+center[1], center[2]); cam.rotation_euler = [math.radians(a) for a in rot]
        sc.render.filepath = SP+f"{prefix}_{name}.png"; bpy.ops.render.render(write_still=True)
pose = {}
def rot(n, ax, deg):
    e = list(pose.get(n, (0, 0, 0))); e[ax] = math.radians(deg); pose[n] = tuple(e)
def apply_pose():
    done = {}
    def W(n):
        if n in done: return done[n]
        p = PARENT[n]; R = Matrix.LocRotScale(None, Euler(pose.get(n, (0, 0, 0))), None)
        mtx = Matrix.Translation(joints[n])@R if p is None else W(p)@Matrix.Translation(joints[n]-joints[p])@R
        done[n] = mtx; return mtx
    for n, o in parts.items(): o.matrix_world = W(n)
    bpy.context.view_layer.update()

views("c_rest", which=("front",))
rot("LeftUpperArm", 0, -35); rot("RightUpperArm", 0, 35); rot("LeftLowerArm", 0, -40); rot("RightLowerArm", 0, -30)
rot("LeftUpperLeg", 0, 30); rot("RightUpperLeg", 0, -30); rot("LeftLowerLeg", 0, -20); rot("Head", 2, 25)
apply_pose(); views("c_walk", which=("front", "side"))
pose.clear(); rot("RightUpperArm", 1, -80); rot("LeftUpperArm", 1, 80); rot("RightLowerArm", 0, 70); rot("LeftLowerArm", 0, -70)
rot("LeftUpperLeg", 0, -70); rot("LeftLowerLeg", 0, 80); rot("RightUpperLeg", 0, 40); rot("Head", 0, -20)
apply_pose(); views("c_hard", which=("front", "side", "back"))
pose.clear(); apply_pose()

tot = 0
for o in parts.values():
    o.data.calc_loop_triangles(); tot += len(o.data.loop_triangles)
print("TOTAL TRIS", tot)
bpy.ops.wm.save_as_mainfile(filepath=SP+"pak_udin_split3.blend")
if EXPORT:
    OUT = "D:/Data Gina/File Roblox/Kampung Sandbox/assets/models/npc_pak_udin/parts/"
    os.makedirs(OUT, exist_ok=True)
    for n, o in parts.items():
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.export_scene.gltf(filepath=OUT+n+".glb", use_selection=True, export_format='GLB')
    print("EXPORTED")
