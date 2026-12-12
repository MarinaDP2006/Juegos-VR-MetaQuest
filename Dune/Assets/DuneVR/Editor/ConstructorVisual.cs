using UnityEditor;
using UnityEngine;

namespace DuneVR.Herramientas
{
    public static partial class ConstructorDuneVR
    {
        [MenuItem("Dune VR/Hornear oclusión")]
        static void HornearOclusion()
        {
            StaticOcclusionCulling.smallestOccluder = 4f;
            StaticOcclusionCulling.smallestHole = 0.4f;
            StaticOcclusionCulling.backfaceThreshold = 100f;
            if (StaticOcclusionCulling.Compute())
                Debug.Log("Dune VR: oclusión horneada.");
            else
                Debug.LogWarning("Dune VR: no se pudo iniciar el horneado de oclusión.");
        }

        [MenuItem("Dune VR/Aplicar realismo visual")]
        static void Realismo()
        {
            var cielo = RenderSettings.skybox;
            if (cielo == null)
            {
                var cieloShader = Shader.Find("Skybox/Procedural");
                if (cieloShader != null)
                {
                    cielo = new Material(cieloShader) { name = "Cielo Arrakis" };
                    if (cielo.HasProperty("_SkyTint")) cielo.SetColor("_SkyTint", new Color(0.72f, 0.58f, 0.38f));
                    if (cielo.HasProperty("_GroundColor")) cielo.SetColor("_GroundColor", new Color(0.35f, 0.24f, 0.14f));
                    if (cielo.HasProperty("_SunSize")) cielo.SetFloat("_SunSize", 0.055f);
                    if (cielo.HasProperty("_AtmosphereThickness")) cielo.SetFloat("_AtmosphereThickness", 0.72f);
                    RenderSettings.skybox = cielo;
                    Guardar(cielo, CarpetaMat + "/CieloArrakis.mat");
                }
            }
            if (cielo != null)
            {
                if (cielo.HasProperty("_SunSize")) cielo.SetFloat("_SunSize", 0.05f);
                if (cielo.HasProperty("_AtmosphereThickness")) cielo.SetFloat("_AtmosphereThickness", 1.25f);
                EditorUtility.SetDirty(cielo);
            }
            DynamicGI.UpdateEnvironment();

            var sietch = raiz.Find("Sietch Tabr");
            var zona = sietch != null ? sietch.GetComponentInChildren<ZonaDune>() : null;
            if (zona == null)
                zona = System.Array.Find(Object.FindObjectsByType<ZonaDune>(FindObjectsSortMode.None), z => z.nombre == "Sietch Tabr");
            if (zona != null)
            {
                // más luz y menos bruma dentro: antes la sala se perdía en la niebla
                zona.ambiente = Color.Lerp(zona.ambiente, new Color(1f, 0.8f, 0.56f), 0.6f);
                zona.densidadNiebla = Mathf.Min(zona.densidadNiebla, 0.005f);
            }

            // Sin añadir luces extras que superen el límite por objeto en URP Quest: refuerza las existentes sin sombras.
            var lamparas = sietch != null ? sietch.GetComponentsInChildren<Light>(true) : System.Array.Empty<Light>();
            foreach (var luz in lamparas)
            {
                luz.shadows = LightShadows.None;
                luz.intensity = Mathf.Max(luz.intensity, 2.8f);
                luz.range = Mathf.Max(luz.range, 16f);
            }

            var rocaTexturas = TexturasDune.Roca();
            var rocaClaraTexturas = TexturasDune.RocaClara();
            var variantesRoca = CrearVariantesRoca("Roca visual", rocaTexturas);
            var variantesClara = CrearVariantesRoca("Roca clara visual", rocaClaraTexturas);

            AplicarRocas("Sietch Tabr", variantesRoca);
            AplicarRocas("Cañón rocoso", variantesClara);
            AplicarRocas("Macizo rocoso", variantesRoca);
            AplicarRocas("Mesetas lejanas", variantesClara);

            CrearPolvo();
            MarcarOclusores();
            AssetDatabase.SaveAssets();
        }

        static Material[] CrearVariantesRoca(string nombre, TexturasDune.Par par)
        {
            float[] escalas = { 0.55f, 1.1f };
            var resultado = new Material[escalas.Length];
            Shader sh = Shader.Find(ShaderSimple);
            if (sh == null) sh = sombreador != null ? sombreador : Shader.Find(ShaderLit);

            for (int i = 0; i < escalas.Length; i++)
            {
                float tiling = escalas[i];
                string ruta = CarpetaMat + "/" + Limpio(nombre) + "_" + Mathf.RoundToInt(tiling * 100f) + ".mat";
                var m = new Material(sh) { name = nombre + " " + Mathf.RoundToInt(tiling * 100f) };
                m.SetColor("_BaseColor", Color.white);
                m.SetFloat("_Smoothness", 0.08f);
                m.SetTexture("_BaseMap", par.color);
                m.SetTexture("_BumpMap", par.normal);
                if (m.HasProperty("_BumpScale")) m.SetFloat("_BumpScale", 1f);
                m.EnableKeyword("_NORMALMAP");
                m.SetTextureScale("_BaseMap", new Vector2(tiling, tiling));
                m.SetTextureScale("_BumpMap", new Vector2(tiling, tiling));
                Guardar(m, ruta);
                resultado[i] = AssetDatabase.LoadAssetAtPath<Material>(ruta);
            }
            return resultado;
        }

        static void AplicarRocas(string nombreGrupo, Material[] variantes)
        {
            var grupo = raiz.Find(nombreGrupo);
            if (grupo == null || variantes == null || variantes.Length < 2) return;

            foreach (var r in grupo.GetComponentsInChildren<Renderer>(true))
            {
                if (r is ParticleSystemRenderer || r.GetComponent<TMPro.TMP_Text>() != null) continue;
                var matActual = r.sharedMaterial;
                if (matActual != roca && matActual != rocaClara && matActual != rocaSietch) continue;

                Vector3 e = r.bounds.size;
                float mayor = Mathf.Max(e.x, e.y, e.z);
                int idx = mayor > 8f ? 0 : 1;
                r.sharedMaterial = variantes[idx];
            }
        }

        static void CrearPolvo()
        {
            if (matParticula == null)
                matParticula = AssetDatabase.LoadAssetAtPath<Material>(CarpetaMat + "/Particulas.mat");

            var anterior = raiz.Find("Polvo de desierto");
            if (anterior != null) Object.DestroyImmediate(anterior.gameObject);
            var go = new GameObject("Polvo de desierto");
            go.transform.SetParent(raiz, false);
            var ps = go.AddComponent<ParticleSystem>();
            var main = ps.main;
            main.loop = true;
            main.playOnAwake = true;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.maxParticles = 60;
            main.startLifetime = new ParticleSystem.MinMaxCurve(5f, 8f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.15f, 0.45f);
            main.startSize = new ParticleSystem.MinMaxCurve(0.025f, 0.06f);
            var emission = ps.emission;
            emission.rateOverTime = 8f;
            var shape = ps.shape;
            shape.shapeType = ParticleSystemShapeType.Box;
            shape.scale = new Vector3(5f, 2f, 5f);
            var renderer = ps.GetComponent<ParticleSystemRenderer>();
            if (matParticula != null) renderer.sharedMaterial = matParticula;
            renderer.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            renderer.receiveShadows = false;
            go.AddComponent<PolvoDesierto>();
        }

        static void MarcarOclusores()
        {
            foreach (var r in raiz.GetComponentsInChildren<Renderer>(true))
            {
                var go = r.gameObject;
                float mayor = Mathf.Max(r.bounds.size.x, Mathf.Max(r.bounds.size.y, r.bounds.size.z));
                if (!go.isStatic || mayor < 4f) continue;
                GameObjectUtility.SetStaticEditorFlags(go,
                    GameObjectUtility.GetStaticEditorFlags(go) |
                    StaticEditorFlags.OccluderStatic |
                    StaticEditorFlags.OccludeeStatic);
            }
        }
    }
}
