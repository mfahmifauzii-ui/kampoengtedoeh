"""Tripo GLB (meshopt) -> GLB polos tanpa kompresi, titik disatukan, didecimate.
Pakai: blender -b -P decimate_glb.py -- SRC OUT TARGET_TRIS
Auto Setup menambah 15-21% segitiga: TARGET = batas akhir / 1.21.
"""
import sys

import bmesh
import bpy

src, out, target = sys.argv[sys.argv.index("--") + 1:][:3]
target = int(target)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
ob = [o for o in bpy.data.objects if o.type == "MESH"][0]
bpy.context.view_layer.objects.active = ob
ob.select_set(True)
bm = bmesh.new()
bm.from_mesh(ob.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
bm.to_mesh(ob.data)
bm.free()
ob.data.calc_loop_triangles()
n0 = len(ob.data.loop_triangles)
m = ob.modifiers.new("d", "DECIMATE")
m.ratio = min(1.0, target / n0)
m.delimit = {"UV"}
bpy.ops.object.modifier_apply(modifier="d")
ob.data.calc_loop_triangles()
print(f"TRIS {n0} -> {len(ob.data.loop_triangles)}")
bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_format="GLB")
