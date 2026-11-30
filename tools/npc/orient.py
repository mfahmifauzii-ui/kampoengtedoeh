import bpy, math
from mathutils import Matrix, Vector
GLB=r"D:\Data Gina\File Roblox\Kampung Sandbox\assets\models\npc_pak_udin\pak_udin_tripo.glb"
def load_oriented():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=GLB)
    ob=[o for o in bpy.data.objects if o.type=="MESH"][0]
    me=ob.data
    rot=Matrix.Rotation(math.radians(-90),4,'Z')
    me.transform(rot)
    zs=[v.co.z for v in me.vertices]; xs=[v.co.x for v in me.vertices]; ys=[v.co.y for v in me.vertices]
    s=5.0/(max(zs)-min(zs))
    me.transform(Matrix.Translation(Vector((-(max(xs)+min(xs))/2,-(max(ys)+min(ys))/2,-min(zs)))))
    me.transform(Matrix.Scale(s,4))
    ob.matrix_world=Matrix.Identity(4); ob.name="PakUdin"
    return ob
if __name__=="__main__":
    ob=load_oriented(); me=ob.data
    pts=[v.co for v in me.vertices]
    print("scale ok z", min(p.z for p in pts), max(p.z for p in pts), "x", min(p.x for p in pts), max(p.x for p in pts), "y", min(p.y for p in pts), max(p.y for p in pts))
    z=0.0
    while z<5.0:
        xs=sorted(p.x for p in pts if z<=p.z<z+0.1)
        iv=[]
        for x in xs:
            if iv and x-iv[-1][1]<0.12: iv[-1][1]=x
            else: iv.append([x,x])
        print("ROW z=%.1f"%z, " ".join("[%.2f,%.2f]"%(a,b) for a,b in iv))
        z+=0.1
