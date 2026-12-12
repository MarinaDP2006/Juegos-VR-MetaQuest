using System.Collections.Generic;
using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Junta muchas piezas rígidas (cada una pegada a un hueso) en una sola malla con esqueleto.
    /// Así un robot vestido entero es un único SkinnedMeshRenderer con 3-6 materiales, en vez de 40 objetos:
    /// pocas llamadas de dibujo, que es lo que más cuesta en Quest.
    /// </summary>
    public class MallaArticulada
    {
        struct Pieza
        {
            public Mesh malla;
            public int hueso;
            public Matrix4x4 enHueso;
            public Material material;
        }

        readonly List<Transform> huesos = new List<Transform>();
        readonly List<Pieza> piezas = new List<Pieza>();

        public int Hueso(Transform t)
        {
            int i = huesos.IndexOf(t);
            if (i >= 0) return i;
            huesos.Add(t);
            return huesos.Count - 1;
        }

        /// <summary>Añade una pieza pegada a <paramref name="hueso"/>, colocada con posición, giro y escala locales a ese hueso.</summary>
        public void Agregar(Mesh malla, Transform hueso, Material material, Vector3 pos, Quaternion giro, Vector3 escala)
        {
            piezas.Add(new Pieza { malla = malla, hueso = Hueso(hueso), enHueso = Matrix4x4.TRS(pos, giro, escala), material = material });
        }

        public void Agregar(Mesh malla, Transform hueso, Material material, Vector3 pos)
            => Agregar(malla, hueso, material, pos, Quaternion.identity, Vector3.one);

        public void Agregar(Mesh malla, Transform hueso, Material material, Vector3 pos, Quaternion giro)
            => Agregar(malla, hueso, material, pos, giro, Vector3.one);

        /// <summary>Construye la malla con los huesos en su postura actual (la de reposo) y la pone en un SkinnedMeshRenderer hijo de <paramref name="raiz"/>.</summary>
        public SkinnedMeshRenderer Construir(Transform raiz, string nombre)
        {
            var materiales = new List<Material>();
            var trisPorMaterial = new List<List<int>>();
            var v = new List<Vector3>();
            var n = new List<Vector3>();
            var uv = new List<Vector2>();
            var pesos = new List<BoneWeight>();

            Matrix4x4 raizInv = raiz.worldToLocalMatrix;
            foreach (var p in piezas)
            {
                int mi = materiales.IndexOf(p.material);
                if (mi < 0)
                {
                    materiales.Add(p.material);
                    trisPorMaterial.Add(new List<int>());
                    mi = materiales.Count - 1;
                }
                // de la pieza al espacio de la raíz, pasando por el hueso en reposo
                Matrix4x4 m = raizInv * huesos[p.hueso].localToWorldMatrix * p.enHueso;
                int b0 = v.Count;
                var pv = p.malla.vertices;
                var pn = p.malla.normals;
                var puv = p.malla.uv;
                for (int i = 0; i < pv.Length; i++)
                {
                    v.Add(m.MultiplyPoint3x4(pv[i]));
                    n.Add(m.MultiplyVector(pn[i]).normalized);
                    uv.Add(i < puv.Length ? puv[i] : Vector2.zero);
                    pesos.Add(new BoneWeight { boneIndex0 = p.hueso, weight0 = 1f });
                }
                foreach (int t in p.malla.triangles) trisPorMaterial[mi].Add(b0 + t);
            }

            var malla = new Mesh { name = nombre };
            if (v.Count > 65000) malla.indexFormat = UnityEngine.Rendering.IndexFormat.UInt32;
            malla.SetVertices(v);
            malla.SetNormals(n);
            malla.SetUVs(0, uv);
            malla.boneWeights = pesos.ToArray();
            malla.subMeshCount = materiales.Count;
            for (int i = 0; i < materiales.Count; i++) malla.SetTriangles(trisPorMaterial[i], i);
            var poses = new Matrix4x4[huesos.Count];
            for (int i = 0; i < huesos.Count; i++) poses[i] = huesos[i].worldToLocalMatrix * raiz.localToWorldMatrix;
            malla.bindposes = poses;
            malla.RecalculateBounds();

            var o = new GameObject(nombre);
            o.transform.SetParent(raiz, false);
            var smr = o.AddComponent<SkinnedMeshRenderer>();
            smr.sharedMesh = malla;
            smr.bones = huesos.ToArray();
            smr.rootBone = huesos.Count > 0 ? huesos[0] : raiz;
            smr.sharedMaterials = materiales.ToArray();
            smr.quality = SkinQuality.Bone1;   // cada vértice sigue a un solo hueso: lo más barato
            smr.updateWhenOffscreen = false;
            smr.localBounds = new Bounds(Vector3.zero, new Vector3(2.6f, 2.6f, 2.6f));   // en el espacio del hueso raíz; holgado para los brazos en movimiento
            return smr;
        }
    }
}
