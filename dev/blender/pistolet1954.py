"""Knox Retro Ray Gun 0.5.0 « le pistolet de 1954 » : modèles 3D, textures et rendus, faits dans Blender (sans fenêtre).

    blender -b --factory-startup -P dev/blender/pistolet1954.py -- [--rapide] [--sans-rendus]

(depuis la racine du dépôt). Version V1 « tôle lithographiée », choisie par le joueur le 03/12/2026 sur la page de
choix (trois maquettes faites avec les mêmes outils). Deux états :
  inachevé (RetroRayGun.RayPistol1954Unfinished) : deux coupelles vides, deux fils qui pendent ;
  terminé  (RetroRayGun.RayPistol1954)           : un ampli dans chaque coupelle.

Pour chaque état :
  1. construit le maillage low-poly (p1954/modele.py), le met à l'échelle et cale le bas de la crosse sur celui du
     M9 du jeu (M9_Pistol.x) : les points d'attache Bip01_Prop2 du M9 (dans la main) restent valables ;
  2. lisse par angle (38°), déplie les uv (Smart UV), cuit 6 passes à 256 px (position, normale, matières, AO,
     arêtes) et peint la texture à la manière du jeu (p1954/peinture.py), réduite à 128 x 128 ;
  3. écrit le modèle .x et la texture dans le mod, le fichier .blend dans dev/blender/, et les mesures (triangles,
     boîte, bout du canon, point de pose au sol) dans dev/blender/pistolet1954_mesures.json : RRG_Models.txt et le
     banc dev/test_1954.lua s'en servent ;
  4. rendus (dev/blender/rendus/, non versionné) : caméra du jeu (orthographique, 30° vers le bas), debout 3/4 et
     posé au sol ; gros plan ; source et masque des icônes ; calage sur le M9 (vue de côté, M9 en transparence).
Les icônes 32 x 32 et les images du README : dev/blender/pistolet1954_images.py, après ce script.
Le M9 du jeu est lu pour l'échelle et le calage seulement : rien n'en est copié dans le mod.
"""
import json, math, os, sys
import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "p1954"))
import geo, modele, peinture as PT, pngio, xfile  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
MEDIA = os.path.join(ROOT, "mod", "Contents", "mods", "RetroRayGun", "42", "media")
REN = os.path.join(HERE, "rendus")
GAME = os.path.expanduser("~/Library/Application Support/Steam/steamapps/common/ProjectZomboid/"
                          "Project Zomboid.app/Contents/Java/media")
BAKE, TEX = 256, 128
VIEW = Vector((-math.cos(math.radians(30)) / math.sqrt(2), math.cos(math.radians(30)) / math.sqrt(2),
               -math.sin(math.radians(30))))
RIGHT = VIEW.cross(Vector((0, 0, 1))).normalized()
UP = RIGHT.cross(VIEW).normalized()
PX_JEU, PX_GROS = 2800.0, 5200.0
FAST = False

# Bas de la crosse du M9 du jeu (M9_Pistol.x, repère du jeu, mesuré le 03/12/2026) : sommets à z >= 0,03,
# y de -0,0020 à 0,0324 (milieu 0,0152), z jusqu'à 0,0611. Le bas de la crosse du jouet est posé au même endroit.
M9_CROSSE_Y = 0.0152
M9_CROSSE_BAS = 0.0611
ETATS = {
    "unfinished": {"nom": "RayPistol1954Unfinished", "blend": "pistolet1954_inacheve", "graine": 11},
    "finished": {"nom": "RayPistol1954", "blend": "pistolet1954", "graine": 18},
}


# ------------------------------------------------------------------ scène
def reset(samples=64):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    try:
        p = bpy.context.preferences.addons["cycles"].preferences
        p.compute_device_type = "METAL"; p.get_devices()
        for d in p.devices:
            d.use = True
        sc.cycles.device = "GPU"
    except Exception:
        sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.world = bpy.data.worlds.new("monde")
    sc.world.light_settings.distance = 0.012          # distance de l'AO pour un objet de 0,15
    return sc


def daylight(strength_bg=0.78, sun=1.25, sun_dir=(0.30, -0.55, 0.78)):
    """Lumière du jour douce (la même que les maquettes de la page de choix)."""
    w = bpy.context.scene.world
    w.use_nodes = True
    bg = w.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = (0.80, 0.80, 0.78, 1)
    bg.inputs["Strength"].default_value = strength_bg
    L = bpy.data.lights.new("soleil", "SUN")
    L.energy = sun; L.angle = math.radians(35); L.color = (1.0, 0.97, 0.92)
    o = bpy.data.objects.new("soleil", L)
    o.rotation_euler = Vector(sun_dir).to_track_quat("Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)


def select_only(obs, active=None):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = active or obs[0]


# ------------------------------------------------------------------ construction, calage, uv
def build(state):
    parts = modele.pieces(state)
    info = [{"cat": p.cat, "center": tuple(p.center), "axis": tuple(p.axis), "name": p.name} for p in parts]
    cats = {k: v[0] for k, v in PT.CATS.items()}
    ob = geo.to_object(parts, ETATS[state]["nom"], cats)
    mounts = [i for i, p in enumerate(info) if p["name"] in ("cup", "amp")]
    mk = ob.data.attributes.new("mount", "FLOAT", "FACE")
    pidx = ob.data.attributes["part"]
    mk.data.foreach_set("value", [1.0 if d.value in mounts else 0.0 for d in pidx.data])
    s = modele.ECHELLE
    ob.data.transform(Matrix.Scale(s, 4))
    # calage : le bas de la crosse (sommets à moins de 1,6 cm du point le plus bas) sur celui du M9
    zs = [v.co.z for v in ob.data.vertices]
    zmin = min(zs)
    ys = [v.co.y for v in ob.data.vertices if v.co.z <= zmin + 0.016]
    dy = M9_CROSSE_Y - (min(ys) + max(ys)) / 2
    dz = -M9_CROSSE_BAS - zmin
    ob.data.transform(Matrix.Translation((0.0, dy, dz)))
    ob["design_scale"] = s
    ob["shift"] = (0.0, dy, dz)
    select_only([ob])
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))
    return ob, info


def unwrap(ob):
    select_only([ob])
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0, area_weight=0.0, correct_aspect=True,
                             scale_to_bounds=False)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, margin=0.010, shape_method="CONCAVE")
    bpy.ops.object.mode_set(mode="OBJECT")


# ------------------------------------------------------------------ cuisson des passes
def new_float(name, n):
    img = bpy.data.images.get(name)
    if img:
        bpy.data.images.remove(img)
    img = bpy.data.images.new(name, n, n, alpha=True, float_buffer=True)
    img.colorspace_settings.name = "Non-Color"
    return img


def pass_nodes(m, kind, img):
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
    nt.nodes.active = tex
    if kind == "ao":
        d = nt.nodes.new("ShaderNodeBsdfDiffuse")
        nt.links.new(d.outputs[0], out.inputs["Surface"]); return
    em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(em.outputs[0], out.inputs["Surface"])
    if kind == "pos":
        tc = nt.nodes.new("ShaderNodeTexCoord")
        ma = nt.nodes.new("ShaderNodeVectorMath"); ma.operation = "MULTIPLY_ADD"
        ma.inputs[1].default_value = (4, 4, 4); ma.inputs[2].default_value = (0.5, 0.5, 0.5)
        nt.links.new(tc.outputs["Object"], ma.inputs[0]); nt.links.new(ma.outputs[0], em.inputs["Color"])
    elif kind == "nrm":
        g = nt.nodes.new("ShaderNodeNewGeometry")
        ma = nt.nodes.new("ShaderNodeVectorMath"); ma.operation = "MULTIPLY_ADD"
        ma.inputs[1].default_value = (0.5, 0.5, 0.5); ma.inputs[2].default_value = (0.5, 0.5, 0.5)
        nt.links.new(g.outputs["Normal"], ma.inputs[0]); nt.links.new(ma.outputs[0], em.inputs["Color"])
    elif kind == "id":
        at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_type = "GEOMETRY"; at.attribute_name = "partf"
        dv = nt.nodes.new("ShaderNodeMath"); dv.operation = "DIVIDE"; dv.inputs[1].default_value = 64.0
        nt.links.new(at.outputs["Fac"], dv.inputs[0])
        cb = nt.nodes.new("ShaderNodeCombineColor")
        cb.inputs[0].default_value = m["cat_id"] / 32.0
        nt.links.new(dv.outputs[0], cb.inputs[1])
        cb.inputs[2].default_value = 1.0
        nt.links.new(cb.outputs[0], em.inputs["Color"])
    elif kind == "edge":
        bev = nt.nodes.new("ShaderNodeBevel"); bev.samples = 8; bev.inputs["Radius"].default_value = 0.0016
        g = nt.nodes.new("ShaderNodeNewGeometry")
        d = nt.nodes.new("ShaderNodeVectorMath"); d.operation = "DOT_PRODUCT"
        nt.links.new(bev.outputs[0], d.inputs[0]); nt.links.new(g.outputs["Normal"], d.inputs[1])
        s = nt.nodes.new("ShaderNodeMath"); s.operation = "SUBTRACT"; s.inputs[0].default_value = 1.0
        nt.links.new(d.outputs["Value"], s.inputs[1])
        k = nt.nodes.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.use_clamp = True
        k.inputs[1].default_value = 5.0
        nt.links.new(s.outputs[0], k.inputs[0]); nt.links.new(k.outputs[0], em.inputs["Color"])


def bake_pass(ob, kind, margin=8, samples=1):
    img = new_float("bake_" + kind + str(margin), BAKE)
    for m in ob.data.materials:
        pass_nodes(m, kind, img)
    sc = bpy.context.scene
    sc.cycles.samples = samples
    select_only([ob])
    bpy.ops.object.bake(type="AO" if kind == "ao" else "EMIT", margin=margin, margin_type="EXTEND", use_clear=True,
                        target="IMAGE_TEXTURES")
    a = np.empty(BAKE * BAKE * 4, np.float32)
    img.pixels.foreach_get(a)
    return a.reshape(BAKE, BAKE, 4)


def bake_all(ob):
    B = {}
    p = bake_pass(ob, "pos")
    obj = (p[..., :3] - 0.5) / 4.0
    B["pos"] = (obj - np.array(list(ob["shift"]), np.float32)) / ob["design_scale"]      # coordonnées de dessin
    n = bake_pass(ob, "nrm")
    B["nrm"] = n[..., :3] * 2 - 1
    i = bake_pass(ob, "id")
    B["cat"] = np.round(i[..., 0] * 32).astype(int)
    B["part"] = np.round(i[..., 1] * 64).astype(int)
    m0 = bake_pass(ob, "id", margin=0)
    B["mask"] = m0[..., 2] > 0.5
    B["ao"] = bake_pass(ob, "ao", samples=24 if FAST else 96)[..., 0]
    B["edge"] = bake_pass(ob, "edge", samples=16 if FAST else 48)[..., 0]
    return B


def texture(ob, info, nom, seed):
    B = bake_all(ob)
    c = PT.paint(B, info, seed=seed)
    c128 = PT.grain(PT.down(c, BAKE // TEX), seed=seed + 1, amp=5.0)
    path = os.path.join(MEDIA, "textures", "RetroRayGun", nom + ".png")
    pngio.write(path, c128[::-1])                     # Blender : ligne 0 en bas ; PNG : ligne 0 en haut
    pngio.write(os.path.join(REN, nom + "_texture_x4.png"), pngio.up(np.clip(c128[::-1], 0, 255), 4))
    return path, float(B["mask"].mean())


def final_material(ob, png, name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(png, check_existing=False)
    t.image.colorspace_settings.name = "sRGB"
    t.interpolation = "Linear"; t.extension = "EXTEND"
    nt.links.new(t.outputs["Color"], d.inputs["Color"]); nt.links.new(d.outputs[0], out.inputs["Surface"])
    ob.data.materials.clear(); ob.data.materials.append(m)
    for p in ob.data.polygons:
        p.material_index = 0
    return m


def texel_density(ob):
    me = ob.data
    uv = me.uv_layers.active.data
    vals = []
    for p in me.polygons:
        a3 = p.area
        if a3 < 1e-9:
            continue
        pts = [uv[li].uv for li in p.loop_indices]
        a2 = 0.0
        for k in range(1, len(pts) - 1):
            e1, e2 = pts[k] - pts[0], pts[k + 1] - pts[0]
            a2 += abs(e1.x * e2.y - e1.y * e2.x) / 2
        vals.append((math.sqrt(a2 * TEX * TEX / a3), a3))
    vals.sort()
    tot = sum(w for _, w in vals); acc = 0
    for v, w in vals:
        acc += w
        if acc >= tot / 2:
            return v
    return 0


# ------------------------------------------------------------------ export .x et mesures
def export_x(ob, nom):
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg)
    me = ev.to_mesh()
    V, N, UV, F = xfile.mesh_arrays(me)
    ev.to_mesh_clear()
    path = os.path.join(MEDIA, "models_X", "RetroRayGun", nom + ".x")
    xfile.write_x(path, V, N, UV, F, nom, nom)
    return path, V, F


def mesures(V, F, ob):
    """Dans le repère du jeu (celui du .x et de RRG_Models.txt)."""
    xs = [v[0] for v in V]; ys = [v[1] for v in V]; zs = [v[2] for v in V]
    shift = ob["shift"]; s = ob["design_scale"]
    bore = -(modele.AXE_CANON_Z * s + shift[2])            # axe du canon, z du jeu (bas = +z)
    return {
        "triangles": len(F), "sommets": len(V),
        "volume_signe": xfile.signed_volume(V, F),
        "min": [round(min(xs), 4), round(min(ys), 4), round(min(zs), 4)],
        "max": [round(max(xs), 4), round(max(ys), 4), round(max(zs), 4)],
        # bout du canon : le bord du réflecteur, sur l'axe
        "muzzle": [0.0, round(max(ys), 4), round(bore, 4)],
        # pose au sol : côté gauche (x du jeu le plus grand) contre le sol, retourné de 180° autour de Y
        # (comme le Marteau du jeu : offset x = x max, rotate 180 0 180) : le côté droit, avec les coupelles,
        # regarde en l'air
        "world": [round(max(xs), 4), round((min(ys) + max(ys)) / 2, 4), 0.0],
        "echelle": s, "decalage": [round(c, 5) for c in shift],
    }


# ------------------------------------------------------------------ modèle de référence (M9 du jeu, rendus seulement)
def x_object(path, png, name):
    v, f, uv = xfile.read_x(path)
    me = bpy.data.meshes.new(name)
    V = [xfile.to_game(p) for p in v]                 # le même demi-tour ramène le jeu dans Blender
    F = []
    for face in f:
        for k in range(1, len(face) - 1):
            F.append((face[0], face[k], face[k + 1]))
    me.from_pydata(V, [], F)
    me.validate()
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            uvl.data[li].uv = (uv[vi][0], 1.0 - uv[vi][1])
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    select_only([ob])
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))
    final_material(ob, png, name + "_mat")
    return ob


def m9():
    return x_object(os.path.join(GAME, "models_X/weapons/firearm/M9_Pistol.x"),
                    os.path.join(GAME, "textures/weapons/firearm/M9_Pistol.png"), "M9_jeu")


# ------------------------------------------------------------------ poses, caméra, rendus
def pose_upright(ob, at, yaw=-25.0):
    """Debout sur la crosse, canon vers la droite de l'écran, côté droit (+X) vers la caméra, tourné de 3/4."""
    ob.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(math.radians(-45 + yaw), 4, "Z")
    lift(ob)


def pose_ground(ob, at, spin=0.0):
    """Couché sur le côté gauche (côté droit en l'air, comme le pose RRG_Models.txt), canon vers la droite."""
    X = Vector((0, 0, 1)); Y = Matrix.Rotation(math.radians(spin), 3, "Z") @ RIGHT; Z = X.cross(Y)
    R = Matrix((X, Y, Z)).transposed().to_4x4()
    ob.matrix_world = Matrix.Translation(at) @ R
    lift(ob)


def lift(ob):
    bpy.context.view_layer.update()
    zmin = min((ob.matrix_world @ v.co).z for v in ob.data.vertices)
    ob.location.z -= zmin


def shadow_ground():
    me = bpy.data.meshes.new("sol")
    s = 3.0
    me.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    o = bpy.data.objects.new("sol", me)
    bpy.context.scene.collection.objects.link(o)
    o.is_shadow_catcher = True
    return o


def game_camera(center, px, W, H, view=VIEW):
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("camera_jeu"); cam.type = "ORTHO"
    cam.ortho_scale = max(W, H) / px
    cam.clip_start = 0.01; cam.clip_end = 10
    co = bpy.data.objects.new("camera_jeu", cam)
    sc.collection.objects.link(co)
    co.location = Vector(center) - view * 3
    co.rotation_euler = view.to_track_quat("-Z", "Y").to_euler()
    sc.camera = co
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
    sc.render.film_transparent = True
    return co


def frame(obs, px, W, H, dx=0.0, dy=0.0):
    """Caméra à échelle fixe (px par unité), centrée sur la boîte des objets à l'écran."""
    bpy.context.view_layer.update()
    xs, ys = [], []
    for o in obs:
        for v in o.data.vertices:
            p = o.matrix_world @ v.co
            xs.append(p.dot(RIGHT)); ys.append(p.dot(UP))
    c = RIGHT * ((min(xs) + max(xs)) / 2 + dx) + UP * ((min(ys) + max(ys)) / 2 + dy)
    return game_camera(c, px, W, H)


def render(path, samples=64):
    sc = bpy.context.scene
    sc.cycles.samples = 16 if FAST else samples
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path


def clear_scene_extras():
    for o in list(bpy.context.scene.objects):
        if o.type in ("LIGHT", "CAMERA") or o.name == "sol":
            bpy.data.objects.remove(o)


def icon_render(ob, path, tilt=28.0, roll=30.0):
    """Source de l'icône : vue du côté droit, canon vers le haut à droite, un peu de dessus (les coupelles),
    lumière d'en haut à gauche ; puis le masque des coupelles et des amplis, même pose."""
    sc = bpy.context.scene
    clear_scene_extras()
    w = sc.world
    w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.85
    L = bpy.data.lights.new("cle", "SUN"); L.energy = 1.6; L.angle = math.radians(40)
    lo = bpy.data.objects.new("cle", L); sc.collection.objects.link(lo)
    lo.rotation_euler = Vector((0.8, -0.45, 0.55)).to_track_quat("Z", "Y").to_euler()
    ob.matrix_world = Matrix.Rotation(math.radians(roll), 4, "X") @ Matrix.Rotation(math.radians(tilt), 4, "Y")
    bpy.context.view_layer.update()
    pts = [ob.matrix_world @ v.co for v in ob.data.vertices]
    ys = [p.y for p in pts]; zs = [p.z for p in pts]
    cy, cz = (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2
    span = max(max(ys) - min(ys), max(zs) - min(zs)) * 1.04
    cam = bpy.data.cameras.new("cam_icone"); cam.type = "ORTHO"; cam.ortho_scale = span
    co = bpy.data.objects.new("cam_icone", cam); sc.collection.objects.link(co)
    co.location = (1.0, cy, cz)
    co.rotation_euler = Vector((-1, 0, 0)).to_track_quat("-Z", "Y").to_euler()
    sc.camera = co
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.render.film_transparent = True
    render(path, 48)
    m = bpy.data.materials.new("masque")
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial"); em = nt.nodes.new("ShaderNodeEmission")
    at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_type = "GEOMETRY"; at.attribute_name = "mount"
    nt.links.new(at.outputs["Fac"], em.inputs["Color"]); nt.links.new(em.outputs[0], out.inputs["Surface"])
    keep = list(ob.data.materials)
    ob.data.materials.clear(); ob.data.materials.append(m)
    w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0
    render(path.replace("_icone_source", "_icone_masque"), 8)
    ob.data.materials.clear()
    for k in keep:
        ob.data.materials.append(k)
    w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.78


def calage_m9(ob, path):
    """Vue de côté (depuis +X), le M9 du jeu en transparence dans le même repère : la crosse doit tomber dessus."""
    clear_scene_extras()
    ob.matrix_world = Matrix.Identity(4)
    ref = m9()
    mat = ref.data.materials[0]
    nt = mat.node_tree
    tr = nt.nodes.new("ShaderNodeBsdfTransparent"); mx = nt.nodes.new("ShaderNodeMixShader")
    mx.inputs[0].default_value = 0.55
    out = [n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"][0]
    d = [n for n in nt.nodes if n.type == "BSDF_DIFFUSE"][0]
    nt.links.new(d.outputs[0], mx.inputs[1]); nt.links.new(tr.outputs[0], mx.inputs[2])
    nt.links.new(mx.outputs[0], out.inputs["Surface"])
    daylight()
    view = Vector((-1, 0, 0))
    bpy.context.view_layer.update()
    game_camera(Vector((0, 0.07, 0.0)), 4200.0, 900, 640, view=view)
    render(path, 48)
    bpy.data.objects.remove(ref)


def save_blend(path):
    """Enregistre le .blend (compressé, sans copie .blend1) sans dossier personnel dedans.

    L'interface de départ de Blender (--factory-startup) a un navigateur de fichiers dans l'atelier « Shading » ; son
    dossier est celui de l'utilisateur, et Blender l'écrit dans le .blend (vu le 31/12/2026 : le chemin du dossier
    personnel dans les deux .blend du dépôt depuis la 0.5.0). Le champ est un tampon de taille fixe : une chaîne plus
    courte laisse la fin de l'ancienne derrière son zéro ; on l'écrase d'abord en entier, puis on le vide.
    Contrôle : zstd -dc dev/blender/<fichier>.blend | strings | grep -c /Users/  (doit donner 0).
    """
    for sc in bpy.data.screens:
        for a in sc.areas:
            for sp in a.spaces:
                if sp.type == "FILE_BROWSER" and sp.params:
                    sp.params.directory = b"/" * 1000
                    sp.params.directory = b"//"
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=path, compress=True)


# ------------------------------------------------------------------ principal
def do_state(state, rendus=True):
    e = ETATS[state]
    nom = e["nom"]
    reset()
    ob, info = build(state)
    unwrap(ob)
    png, cov = texture(ob, info, nom, e["graine"])
    final_material(ob, png, nom + "_final")
    xpath, V, F = export_x(ob, nom)
    res = mesures(V, F, ob)
    res.update({"texture": "%dx%d" % (TEX, TEX), "couverture_uv": round(cov, 3),
                "texels_par_unite": round(texel_density(ob)), "pieces": len(info)})
    save_blend(os.path.join(HERE, e["blend"] + ".blend"))
    print("[pistolet1954] %s : %d triangles, uv %.2f, %d px/unite, x %s" % (
        nom, res["triangles"], cov, res["texels_par_unite"], os.path.relpath(xpath, ROOT)))
    if not rendus:
        return res
    # 1. debout 3/4, caméra du jeu
    daylight(); shadow_ground()
    pose_upright(ob, Vector((0, 0, 0)))
    frame([ob], PX_JEU, 700, 520)
    render(os.path.join(REN, nom + "_jeu.png"))
    # 2. posé au sol, côté droit en l'air
    pose_ground(ob, Vector((0, 0, 0)))
    frame([ob], PX_JEU, 700, 360)
    render(os.path.join(REN, nom + "_sol.png"))
    # 3. gros plan, sans sol (aussi pour la mesure du style)
    for o in list(bpy.context.scene.objects):
        if o.name == "sol":
            bpy.data.objects.remove(o)
    pose_upright(ob, Vector((0, 0, 0)))
    frame([ob], PX_GROS, 1100, 820)
    render(os.path.join(REN, nom + "_gros_plan.png"), 96)
    # 4. calage sur le M9 du jeu
    if os.path.exists(os.path.join(GAME, "models_X/weapons/firearm/M9_Pistol.x")):
        calage_m9(ob, os.path.join(REN, nom + "_calage_m9.png"))
    # 5. source de l'icône
    icon_render(ob, os.path.join(REN, nom + "_icone_source.png"))
    return res


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    FAST = "--rapide" in args
    os.makedirs(REN, exist_ok=True)
    out = {"jeu": "42.22.2", "version": "V1 tole lithographiee"}
    for st in ("unfinished", "finished"):
        out[ETATS[st]["nom"]] = do_state(st, rendus="--sans-rendus" not in args)
    with open(os.path.join(HERE, "pistolet1954_mesures.json"), "w") as f:
        json.dump(out, f, indent=1, sort_keys=True)
        f.write("\n")
    print("[pistolet1954] fini")
