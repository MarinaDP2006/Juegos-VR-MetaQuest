using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using TMPro;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using KitComun;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Menú «Dune VR › Construir prototipo»: levanta desde cero una escena con un tramo de Arrakis
    /// para probar los sistemas del README: Sietch Tabr (base Fremen), el cañón rocoso, el mar de dunas,
    /// un refugio del desierto y un campo de especia, con NPC, gusano, calor, tormentas y guardado.
    ///
    /// Dirección de arte: Dune/REFERENCIAS_VISUALES.md. Escala monumental, arquitectura austera,
    /// roca erosionada en estratos, neblina cálida y paleta controlada (PaletaDune). Geometría simple
    /// y siluetas legibles a distancia, pensado para Quest 2/3/3S.
    ///
    /// Usa el XR Origin de la plantilla VR de Unity (XR Interaction Toolkit), como Arcane.
    ///
    /// Solo URP: los materiales usan Universal Render Pipeline/Lit, Simple Lit, Unlit y Particles/Unlit.
    /// El pipeline integrado está en desuso desde Unity 6.5 y no se admite. Antes, ejecuta
    /// «Dune VR › Configurar URP para Quest» una vez por proyecto.
    /// </summary>
    public static partial class ConstructorDuneVR
    {
        const string Carpeta = "Assets/DuneVR";
        const string CarpetaMat = Carpeta + "/Materiales";
        const string CarpetaMallas = Carpeta + "/Mallas";
        const string CarpetaPrefabs = Carpeta + "/Prefabs";
        public const string RutaEscena = Carpeta + "/Escenas/DuneVR_Prototipo.unity";
        public const string RutaEscenaCreacion = Carpeta + "/Escenas/DuneVR_CreacionPersonaje.unity";
        const int CapaSinRayos = 2;   // "Ignore Raycast": NPC y armas no cuentan como suelo ni como sombra

        // mar de dunas
        const float DunasXMin = -160f, DunasXMax = 160f, DunasZMin = 60f, DunasZMax = 380f, Paso = 2f;
        static readonly Vector3 CentroRefugio = new Vector3(46f, 0f, 160f);
        static readonly Vector3 CentroEspecia = new Vector3(-35f, 0f, 235f);

        const string ShaderLit = "Universal Render Pipeline/Lit";
        const string ShaderSimple = "Universal Render Pipeline/Simple Lit";
        const string ShaderUnlit = "Universal Render Pipeline/Unlit";
        const string ShaderParticulas = "Universal Render Pipeline/Particles/Unlit";

        static Shader sombreador, sombreadorSimple;
        static Transform raiz;
        static System.Random azar;
        static Material roca, rocaClara, rocaSietch, arena, arenaEspecia, especia, traje, capa, piel, metal, crys, lampara, invisible;

        [MenuItem("Dune VR/Construir prototipo")]
        public static void Construir()
        {
            if (!PruebasDuneVR.MuestrasImportadas)
            {
                // el XR Origin (andar, girar, teletransporte, agarrar) viene en la muestra Starter Assets del XR Interaction Toolkit
                PruebasDuneVR.ImportarMuestras();
                SessionState.SetBool(ClaveConstruirTrasImportar, true);
                Debug.Log("Dune VR: he importado las muestras del XR Interaction Toolkit. La escena se construye sola al terminar de compilar.");
                return;
            }
            if (!ComprobarRequisitos()) return;
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            azar = new System.Random(1965);
            matParticula = null;
            foreach (var c in new[] { CarpetaMat, CarpetaMallas, CarpetaPrefabs, Carpeta + "/Escenas" }) Directory.CreateDirectory(c);
            sombreador = Shader.Find(ShaderLit);
            sombreadorSimple = Shader.Find(ShaderSimple);
            Materiales();

            Scene escena = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            raiz = new GameObject("Arrakis (prototipo)").transform;

            Light sol = Luz();
            Jugador(new Vector3(0f, 0f, -26f));
            var zonas = new Dictionary<string, ZonaDune>();
            SietchTabr(zonas);
            Canon(zonas);
            Macizo();
            MarDeDunas();
            RefugioDelDesierto(zonas);
            CampoDeEspecia(zonas);
            Mesetas();
            Limites();
            var armas = PrefabsDeArmas();
            Npcs(armas);
            Sistemas(sol, zonas, armas);

            EditorSceneManager.SaveScene(escena, RutaEscena);
            var lista = EditorBuildSettings.scenes.Where(s => s.path != RutaEscena).ToList();
            lista.Insert(0, new EditorBuildSettingsScene(RutaEscena, true));
            EditorBuildSettings.scenes = lista.ToArray();
            AssetDatabase.SaveAssets();
            Debug.Log("Dune VR: prototipo construido en " + RutaEscena + ". Dale a Play o a Build And Run.");
        }

        const string ClaveConstruirTrasImportar = "DuneVR.ConstruirTrasImportar";

        [InitializeOnLoadMethod]
        static void ContinuarTrasImportar()
        {
            if (!SessionState.GetBool(ClaveConstruirTrasImportar, false)) return;
            SessionState.EraseBool(ClaveConstruirTrasImportar);
            EditorApplication.delayCall += () => { if (PruebasDuneVR.MuestrasImportadas) Construir(); };
        }

        /// <summary>URP activo y recursos de TextMeshPro importados; si falta algo, lo explica y no construye.</summary>
        static bool ComprobarRequisitos()
        {
            if (GraphicsSettings.defaultRenderPipeline == null || Shader.Find(ShaderLit) == null)
            {
                EditorUtility.DisplayDialog("Dune VR",
                    "El proyecto no usa URP.\n\nEjecuta primero «Dune VR › Configurar URP para Quest» (instala URP si falta y crea el asset de Quest).", "Vale");
                return false;
            }
            if (AssetDatabase.FindAssets("t:TMP_Settings").Length == 0)
            {
                EditorUtility.DisplayDialog("Dune VR",
                    "Faltan los recursos de TextMeshPro.\n\nVe a Window › TextMeshPro › Import TMP Essential Resources y vuelve a construir.", "Vale");
                return false;
            }
            return true;
        }

        // ------------------------------------------------------------ materiales (PaletaDune)
        static void Materiales()
        {
            // superficies mates y grandes (roca, arena, tela): Simple Lit, más barato que Lit en Quest
            // metal, crys, piel y emisivos: Lit
            roca = MatMate("Roca erosionada", PaletaDune.Roca, 0.08f);
            rocaClara = MatMate("Roca clara", PaletaDune.RocaClara, 0.1f);
            rocaSietch = MatMate("Roca del sietch", PaletaDune.RocaSietch, 0.12f);
            arena = MatMate("Arena", PaletaDune.Arena, 0.18f);
            arenaEspecia = MatMate("Arena con especia", PaletaDune.ArenaZonaEspecia, 0.2f);
            especia = Mat("Especia", PaletaDune.Especia, 0.3f, 0f, PaletaDune.Especia, 1.6f);
            traje = Mat("Traje destilador", PaletaDune.TrajeDestilador, 0.35f);
            capa = MatMate("Capa", PaletaDune.Capa, 0.05f);
            piel = Mat("Piel", PaletaDune.Piel, 0.3f);
            metal = Mat("Metal funcional", PaletaDune.MetalFuncional, 0.45f, 0.6f);
            crys = Mat("Diente de gusano (crys)", PaletaDune.Crys, 0.7f);
            lampara = Mat("Lámpara", PaletaDune.LuzLampara, 0.5f, 0f, PaletaDune.LuzLampara, 2.2f);
        }

        // ------------------------------------------------------------ luz, cielo y neblina
        static Light Luz()
        {
            var sol = new GameObject("Sol de Arrakis").AddComponent<Light>();
            sol.transform.SetParent(raiz, false);
            sol.type = LightType.Directional;
            sol.color = PaletaDune.Sol;
            sol.intensity = 1.35f;
            sol.shadows = LightShadows.Soft;
            sol.transform.rotation = Quaternion.Euler(55f, -30f, 0f);   // sol alto y duro: sombras cortas, roca como único cobijo

            var cielo = new Material(Shader.Find("Skybox/Procedural"));
            cielo.SetFloat("_SunSize", 0.04f);
            cielo.SetFloat("_AtmosphereThickness", 1.7f);   // cielo pálido y polvoriento
            cielo.SetColor("_SkyTint", PaletaDune.CieloTinte);
            cielo.SetColor("_GroundColor", PaletaDune.Arena);
            cielo.SetFloat("_Exposure", 1.2f);
            Guardar(cielo, CarpetaMat + "/Cielo.mat");
            RenderSettings.skybox = cielo;
            RenderSettings.sun = sol;
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.Exponential;
            RenderSettings.fogColor = PaletaDune.NeblinaSietch;
            RenderSettings.fogDensity = 0.012f;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = PaletaDune.AmbienteSietch;
            return sol;
        }

        // ------------------------------------------------------------ jugador
        static void Jugador(Vector3 pos)
        {
            string guid = AssetDatabase.FindAssets("XR Origin (XR Rig) t:Prefab").FirstOrDefault();
            if (guid != null)
            {
                var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(AssetDatabase.GUIDToAssetPath(guid));
                var rig = (GameObject)PrefabUtility.InstantiatePrefab(prefab);
                rig.transform.position = pos;
                var gestor = TipoPorNombre("XRInteractionManager");
                if (gestor != null && UnityEngine.Object.FindObjectsByType(gestor).Length == 0)
                    new GameObject("XR Interaction Manager").AddComponent(gestor);
                return;
            }
            Debug.LogWarning("Dune VR: no encuentro el prefab «XR Origin (XR Rig)». Crea el proyecto con la plantilla VR de Unity Hub. Pongo una cámara normal para poder ver la escena.");
            var c = new GameObject("Main Camera", typeof(Camera), typeof(AudioListener));
            c.tag = "MainCamera";
            c.transform.position = pos + Vector3.up * 1.65f;
        }

        // ------------------------------------------------------------ Sietch Tabr (base Fremen)
        static void SietchTabr(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Sietch Tabr");
            // suelo, paredes y techo: una sala excavada en la roca y un túnel hacia el cañón
            Roca(g, "Suelo de la sala", new Vector3(0f, -0.1f, -20f), new Vector3(34f, 0.2f, 44f), rocaSietch);
            Roca(g, "Suelo del túnel", new Vector3(0f, -0.1f, 5f), new Vector3(12f, 0.2f, 14f), rocaSietch);
            Roca(g, "Techo de la sala", new Vector3(0f, 11f, -20f), new Vector3(38f, 6f, 44f), rocaSietch);
            Roca(g, "Techo del túnel", new Vector3(0f, 9.25f, 5f), new Vector3(12f, 9.5f, 14f), roca);
            Roca(g, "Pared oeste", new Vector3(-15.5f, 4f, -20f), new Vector3(7f, 8f, 44f), rocaSietch);
            Roca(g, "Pared este", new Vector3(15.5f, 4f, -20f), new Vector3(7f, 8f, 44f), rocaSietch);
            Roca(g, "Pared del fondo", new Vector3(0f, 4f, -39.5f), new Vector3(38f, 8f, 5f), rocaSietch);
            Roca(g, "Pared norte O", new Vector3(-10.75f, 4f, -4f), new Vector3(16.5f, 8f, 4f), rocaSietch);
            Roca(g, "Pared norte E", new Vector3(10.75f, 4f, -4f), new Vector3(16.5f, 8f, 4f), rocaSietch);
            Roca(g, "Túnel O", new Vector3(-4.25f, 2.25f, 5f), new Vector3(3.5f, 4.5f, 14f), roca);
            Roca(g, "Túnel E", new Vector3(4.25f, 2.25f, 5f), new Vector3(3.5f, 4.5f, 14f), roca);

            // estratos y nichos: formas funcionales, sin ornamento
            for (int i = 0; i < 6; i++)
            {
                float z = -34f + i * 5f;
                Bloque(g, "Nicho O " + i, new Vector3(-11.9f, 2.2f, z), new Vector3(0.3f, 2.6f, 2.2f), roca);
                Bloque(g, "Nicho E " + i, new Vector3(11.9f, 2.2f, z), new Vector3(0.3f, 2.6f, 2.2f), roca);
            }
            Bloque(g, "Banco de piedra", new Vector3(0f, 0.25f, -35.5f), new Vector3(14f, 0.5f, 1.2f), roca, true);

            // lámparas cálidas, pocas y sin sombras (rendimiento en Quest)
            // (seis: la sala tiene que verse; antes era una cueva a oscuras)
            foreach (var p in new[] { new Vector3(-7f, 6.5f, -12f), new Vector3(7f, 6.5f, -12f), new Vector3(-7f, 6.5f, -20f), new Vector3(7f, 6.5f, -20f), new Vector3(-7f, 6.5f, -28f), new Vector3(7f, 6.5f, -28f) })
            {
                Cilindro(g, "Lámpara", p, 0.18f, 0.4f, lampara);
                PuntoDeLuz(g, p + Vector3.down * 0.4f, PaletaDune.LuzLampara, 2.4f, 14f);
            }

            // mesa de trabajo y almacén (lugares de las rutinas)
            Bloque(g, "Mesa de trabajo", new Vector3(-8f, 0.45f, -18f), new Vector3(2.4f, 0.9f, 1.1f), metal, true);
            for (int i = 0; i < 4; i++)
                Bloque(g, "Contenedor " + i, new Vector3(-10f + (i % 2) * 1.1f, 0.4f + (i / 2) * 0.8f, -26f), new Vector3(1f, 0.8f, 1f), metal, true);

            // consola de guardado manual
            var consola = Grupo("Consola de guardado", g);
            consola.localPosition = new Vector3(-8f, 0f, -31f);
            Bloque(consola, "Pie", new Vector3(0f, 0.5f, 0f), new Vector3(0.6f, 1f, 0.5f), roca, true);
            var placa = Bloque(consola, "Placa", new Vector3(0f, 1.05f, 0f), new Vector3(0.5f, 0.06f, 0.4f), especia, false);
            var cg = consola.gameObject.AddComponent<ConsolaGuardado>();
            cg.punto = placa.transform;
            cg.radio = 0.4f;
            Texto(consola, "GUARDAR", new Vector3(0f, 1.6f, 0f), 0.25f, PaletaDune.TextoHUD, Quaternion.identity);
            cg.ayuda = Texto(consola, "Empuñadura: guardar partida", new Vector3(0f, 1.35f, 0f), 0.1f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
            cg.ayuda.SetActive(false);

            // soportes de equipamiento
            Puesto(g, "Cuchillo crys", new Vector3(7f, 0f, -31f));
            Puesto(g, "Espada", new Vector3(9.5f, 0f, -31f));
            Texto(g, "EQUIPO", new Vector3(8.25f, 2.3f, -31f), 0.25f, PaletaDune.TextoHUD, Quaternion.identity);

            // muñeco de práctica
            var muneco = Grupo("Muñeco de práctica", g);
            muneco.localPosition = new Vector3(8f, 0f, -20f);
            Cilindro(muneco, "Base", new Vector3(0f, 0.1f, 0f), 0.4f, 0.2f, roca, null, true);
            var cuerpo = Grupo("Cuerpo", muneco);
            Cilindro(cuerpo, "Poste", new Vector3(0f, 0.8f, 0f), 0.08f, 1.6f, metal);
            Cilindro(cuerpo, "Saco", new Vector3(0f, 1.3f, 0f), 0.28f, 0.9f, capa);
            var col = muneco.gameObject.AddComponent<BoxCollider>();
            col.isTrigger = true;
            col.center = new Vector3(0f, 1.3f, 0f);
            col.size = new Vector3(0.7f, 1.1f, 0.7f);
            var mp = muneco.gameObject.AddComponent<MunecoPractica>();
            mp.cuerpo = cuerpo;
            mp.marcador = Texto(muneco, "Golpes: 0", new Vector3(0f, 2.2f, 0f), 0.12f, PaletaDune.TextoHUD, Quaternion.identity).GetComponent<TextMeshPro>();

            Texto(g, "SIETCH TABR", new Vector3(0f, 6.2f, -37f), 0.8f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);

            zonas["sietch"] = Zona("Sietch Tabr", new Vector3(0f, 5f, -16f), new Vector3(30f, 12f, 56f),
                PaletaDune.NeblinaSietch, 0.012f, PaletaDune.AmbienteSietch, 0.7f, 0.08f, true);
            Refugio("Sietch Tabr", new Vector3(0f, 5f, -16f), new Vector3(30f, 12f, 56f), new Vector3(0f, 0.05f, -24f));
        }

        static void Puesto(Transform padre, string objeto, Vector3 pos)
        {
            var p = Grupo("Soporte " + objeto, padre);
            p.localPosition = pos;
            Bloque(p, "Pie", new Vector3(0f, 0.6f, 0f), new Vector3(0.15f, 1.2f, 0.15f), metal, true);
            Bloque(p, "Brazo", new Vector3(0f, 1.2f, 0f), new Vector3(0.9f, 0.06f, 0.12f), metal, false);
            var muestra = Grupo("Muestra", p);
            muestra.localPosition = new Vector3(0f, 1.35f, 0f);
            muestra.localRotation = Quaternion.Euler(0f, 90f, 0f);
            ModeloArma(objeto, muestra, false);
            var marca = Bloque(p, "Equipado", new Vector3(0f, 1.05f, 0.08f), new Vector3(0.5f, 0.03f, 0.02f), especia, false);
            var pe = p.gameObject.AddComponent<PuestoEquipamiento>();
            pe.objeto = objeto;
            pe.punto = muestra;
            pe.radio = 0.45f;
            pe.marcaEquipado = marca;
            pe.ayuda = Texto(p, objeto + "\nEmpuñadura: llevar / dejar", new Vector3(0f, 1.8f, 0f), 0.09f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
            pe.ayuda.SetActive(false);
        }

        // ------------------------------------------------------------ cañón rocoso
        static float AnchoCanon(float z) => 7f + 2.5f * Mathf.Sin(z * 0.09f);

        static void Canon(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Cañón rocoso");
            Roca(g, "Suelo del cañón", new Vector3(0f, -0.1f, 41f), new Vector3(36f, 0.2f, 62f), rocaClara);
            for (float z = 12f; z < 72f; z += 6f)
            {
                for (int lado = -1; lado <= 1; lado += 2)
                {
                    float dentro = AnchoCanon(z + 3f);
                    float alto = 20f + R(0f, 12f);
                    var pared = Roca(g, "Pared", new Vector3(lado * (dentro + 19f) / 2f, alto / 2f, z + 3f), new Vector3(19f - dentro, alto, 7f), roca);
                    pared.transform.rotation = Quaternion.Euler(0f, R(-4f, 4f), R(-1.5f, 1.5f));
                    // estrato superior desplazado: roca erosionada por capas
                    float alto2 = R(3f, 7f);
                    Roca(g, "Estrato", new Vector3(lado * (dentro + 22f) / 2f + lado * R(0.5f, 2f), alto + alto2 / 2f, z + 3f + R(-1f, 1f)),
                        new Vector3(17f - dentro, alto2, R(5f, 8f)), rocaClara);
                }
            }
            // rocas sueltas en el fondo: rutas y escondites
            for (int i = 0; i < 9; i++)
            {
                float z = R(18f, 66f);
                float x = R(-1f, 1f) * (AnchoCanon(z) - 2.5f);
                var b = Roca(g, "Roca suelta", new Vector3(x, 0.6f, z), new Vector3(R(1.2f, 2.8f), R(1f, 2.2f), R(1.2f, 2.8f)), roca);
                b.transform.rotation = Quaternion.Euler(R(-8f, 8f), R(0f, 360f), R(-8f, 8f));
            }
            zonas["canon"] = Zona("Cañones rocosos", new Vector3(0f, 20f, 41f), new Vector3(40f, 50f, 58f),
                PaletaDune.NeblinaCanon, 0.006f, PaletaDune.Ambiente * 0.8f, 1.2f, 0.35f, false);
        }

        // ------------------------------------------------------------ macizo rocoso alrededor del sietch y del cañón
        static void Macizo()
        {
            var g = Grupo("Macizo rocoso");
            for (float x = -75f; x <= 75f; x += 11f)
            {
                for (float z = -75f; z <= 70f; z += 11f)
                {
                    bool sala = Mathf.Abs(x) < 24f && z > -48f && z < 14f;
                    bool canon = Mathf.Abs(x) < 24f && z >= 8f;
                    if (sala || canon) continue;
                    float alto = 16f + R(0f, 26f);
                    var b = Roca(g, "Bloque", new Vector3(x + R(-2f, 2f), alto / 2f - 1f, z + R(-2f, 2f)), new Vector3(R(12f, 16f), alto, R(12f, 16f)), azar.NextDouble() < 0.7 ? roca : rocaClara);
                    b.transform.rotation = Quaternion.Euler(R(-2f, 2f), R(-10f, 10f), R(-2f, 2f));
                }
            }
            // cumbre sobre la sala
            for (int i = 0; i < 8; i++)
                Roca(g, "Cumbre", new Vector3(R(-18f, 18f), 14f + R(2f, 8f), R(-44f, 10f)), new Vector3(R(10f, 16f), R(6f, 14f), R(10f, 16f)), roca);
        }

        // ------------------------------------------------------------ mar de dunas
        /// <summary>Altura de las dunas: crestas largas y asimétricas, más bajas junto al cañón, al refugio y al campo de especia.</summary>
        static float Altura(float x, float z)
        {
            float u = z * 0.13f + Mathf.PerlinNoise(x * 0.008f + 10f, z * 0.008f) * 3.2f + Mathf.Sin(x * 0.028f) * 0.9f;
            float cresta = Mathf.Pow(0.5f + 0.5f * Mathf.Sin(u), 2.2f);
            float h = 8f * cresta + 3.5f * Mathf.PerlinNoise(x * 0.02f, z * 0.02f + 30f);
            h *= Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(64f, 105f, z));          // llano a la salida del cañón
            h *= Aplanar(x, z, CentroRefugio, 14f, 30f, 0f);
            h *= Aplanar(x, z, CentroEspecia, 18f, 34f, 0.35f);
            return h - 0.3f;
        }

        static float Aplanar(float x, float z, Vector3 c, float r0, float r1, float minimo)
        {
            float d = Vector2.Distance(new Vector2(x, z), new Vector2(c.x, c.z));
            return Mathf.Lerp(minimo, 1f, Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(r0, r1, d)));
        }

        static void MarDeDunas()
        {
            var g = Grupo("Mar de dunas");
            var malla = MallaAltura("Dunas", DunasXMin, DunasXMax, DunasZMin, DunasZMax, Paso, 0f, null);
            var o = new GameObject("Dunas");
            o.transform.SetParent(g, false);
            o.AddComponent<MeshFilter>().sharedMesh = malla;
            o.AddComponent<MeshRenderer>().sharedMaterial = arena;
            o.AddComponent<MeshCollider>().sharedMesh = malla;
            o.AddComponent<Superficie>().tipo = Superficie.Tipo.Arena;
            o.isStatic = true;
        }

        static Mesh MallaAltura(string nombre, float x0, float x1, float z0, float z1, float paso, float elevar, Func<float, float, bool> dentro)
        {
            int nx = Mathf.RoundToInt((x1 - x0) / paso) + 1, nz = Mathf.RoundToInt((z1 - z0) / paso) + 1;
            var v = new Vector3[nx * nz];
            var uv = new Vector2[nx * nz];
            for (int j = 0; j < nz; j++)
                for (int i = 0; i < nx; i++)
                {
                    float x = x0 + i * paso, z = z0 + j * paso;
                    v[j * nx + i] = new Vector3(x, Altura(x, z) + elevar, z);
                    uv[j * nx + i] = new Vector2(x * 0.05f, z * 0.05f);
                }
            var t = new List<int>();
            for (int j = 0; j < nz - 1; j++)
                for (int i = 0; i < nx - 1; i++)
                {
                    if (dentro != null && !dentro(x0 + (i + 0.5f) * paso, z0 + (j + 0.5f) * paso)) continue;
                    int a = j * nx + i, b = a + 1, c = a + nx, d = c + 1;
                    t.AddRange(new[] { a, c, b, b, c, d });
                }
            var m = new Mesh { name = nombre };
            if (v.Length > 65000) m.indexFormat = UnityEngine.Rendering.IndexFormat.UInt32;
            m.vertices = v;
            m.uv = uv;
            m.triangles = t.ToArray();
            m.RecalculateNormals();
            m.RecalculateBounds();
            Guardar(m, CarpetaMallas + "/" + nombre + ".asset");
            return m;
        }

        // ------------------------------------------------------------ refugio del desierto
        static void RefugioDelDesierto(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Refugio del desierto");
            g.localPosition = CentroRefugio;
            Roca(g, "Suelo de roca", new Vector3(0f, -0.15f, 0f), new Vector3(16f, 0.7f, 15f), rocaClara);
            var a = Roca(g, "Roca oeste", new Vector3(-6.5f, 4f, 0f), new Vector3(6f, 8.5f, 14f), roca);
            a.transform.localRotation = Quaternion.Euler(0f, 4f, 2f);
            var b = Roca(g, "Roca este", new Vector3(6.5f, 5f, -1f), new Vector3(7f, 10f, 12f), roca);
            b.transform.localRotation = Quaternion.Euler(0f, -6f, -2f);
            var techo = Roca(g, "Saliente", new Vector3(0f, 8.8f, 0f), new Vector3(19f, 2.6f, 15f), roca);
            techo.transform.localRotation = Quaternion.Euler(3f, 0f, 0f);
            Roca(g, "Estrato", new Vector3(1f, 11f, 0.5f), new Vector3(14f, 2f, 11f), rocaClara);
            var zv = new GameObject("Punto de vuelta").transform;
            zv.SetParent(g, false);
            zv.localPosition = new Vector3(0f, 0.25f, 0f);
            var r = Refugio("Refugio del desierto", CentroRefugio + new Vector3(0f, 3.5f, 0f), new Vector3(8f, 7f, 12f), zv.position);
            zonas["refugio"] = Zona("Refugio del desierto", CentroRefugio + new Vector3(0f, 5f, 0f), new Vector3(22f, 14f, 20f),
                PaletaDune.Neblina, 0.004f, PaletaDune.Ambiente * 0.85f, 1.35f, 0.3f, false);
        }

        // ------------------------------------------------------------ campo de especia
        static void CampoDeEspecia(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Campo de especia");
            float radio = 26f;
            var malla = MallaAltura("Arena con especia", CentroEspecia.x - radio, CentroEspecia.x + radio, CentroEspecia.z - radio, CentroEspecia.z + radio, 2f, 0.04f,
                (x, z) => Vector2.Distance(new Vector2(x, z), new Vector2(CentroEspecia.x, CentroEspecia.z)) < radio - R(0f, 4f));
            var o = new GameObject("Arena teñida");
            o.transform.SetParent(g, false);
            o.AddComponent<MeshFilter>().sharedMesh = malla;
            o.AddComponent<MeshRenderer>().sharedMaterial = arenaEspecia;
            o.isStatic = true;

            for (int i = 0; i < 12; i++)
            {
                float ang = R(0f, Mathf.PI * 2f), dist = R(3f, radio - 6f);
                float x = CentroEspecia.x + Mathf.Cos(ang) * dist, z = CentroEspecia.z + Mathf.Sin(ang) * dist;
                var d = Grupo("Depósito de especia " + i, g);
                d.localPosition = new Vector3(x, Altura(x, z), z);
                var visual = Grupo("Especia", d);
                for (int k = 0; k < 3; k++)
                {
                    var s = Primitivo(PrimitiveType.Sphere, visual, "Grano", new Vector3(R(-0.15f, 0.15f), 0.05f, R(-0.15f, 0.15f)), new Vector3(R(0.18f, 0.3f), 0.1f, R(0.18f, 0.3f)), especia);
                    UnityEngine.Object.DestroyImmediate(s.GetComponent<Collider>());
                }
                var dep = d.gameObject.AddComponent<DepositoEspecia>();
                dep.visual = visual.gameObject;
                dep.punto = visual;
                dep.radio = 0.4f;
                dep.ayuda = Texto(d, "Empuñadura: recoger", new Vector3(0f, 0.5f, 0f), 0.08f, PaletaDune.TextoHUD, Quaternion.identity);
                dep.ayuda.SetActive(false);
            }

            var bruma = Particulas(g, "Bruma de especia", new Vector3(CentroEspecia.x, 1f, CentroEspecia.z));
            var main = bruma.main;
            main.startLifetime = new ParticleSystem.MinMaxCurve(6f, 9f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.1f, 0.4f);
            main.startSize = new ParticleSystem.MinMaxCurve(2f, 5f);
            main.startColor = new Color(PaletaDune.Especia.r, PaletaDune.Especia.g, PaletaDune.Especia.b, 0.12f);
            main.maxParticles = 60;
            var em = bruma.emission;
            em.rateOverTime = 7f;
            var sh = bruma.shape;
            sh.shapeType = ParticleSystemShapeType.Circle;
            sh.radius = radio - 6f;
            sh.rotation = new Vector3(-90f, 0f, 0f);

            zonas["especia"] = Zona("Campos de especia", CentroEspecia + new Vector3(0f, 8f, 0f), new Vector3(56f, 30f, 56f),
                Color.Lerp(PaletaDune.Neblina, PaletaDune.Especia, 0.18f), 0.005f, PaletaDune.Ambiente, 1.35f, 0.6f, false);
        }

        // ------------------------------------------------------------ mesetas lejanas: escala monumental entre la neblina
        static void Mesetas()
        {
            var g = Grupo("Mesetas lejanas");
            var sitios = new[] { new Vector3(-190f, 0f, 300f), new Vector3(-90f, 0f, 430f), new Vector3(60f, 0f, 450f), new Vector3(200f, 0f, 340f), new Vector3(210f, 0f, 160f), new Vector3(-215f, 0f, 150f) };
            foreach (var s in sitios)
            {
                float alto = R(55f, 90f);
                var m = Roca(g, "Meseta", s + Vector3.up * (alto / 2f - 2f), new Vector3(R(50f, 90f), alto, R(40f, 70f)), roca);
                m.transform.rotation = Quaternion.Euler(0f, R(0f, 360f), 0f);
                Roca(g, "Estrato", s + Vector3.up * (alto + 3f), new Vector3(R(35f, 60f), 8f, R(30f, 50f)), rocaClara);
            }
        }

        static void Limites()
        {
            var g = Grupo("Límites (invisibles)");
            Muro(g, new Vector3(DunasXMin + 5f, 20f, 150f), new Vector3(2f, 60f, 460f));
            Muro(g, new Vector3(DunasXMax - 5f, 20f, 150f), new Vector3(2f, 60f, 460f));
            Muro(g, new Vector3(0f, 20f, DunasZMax - 5f), new Vector3(330f, 60f, 2f));
            Muro(g, new Vector3(0f, 20f, -80f), new Vector3(330f, 60f, 2f));
        }

        static void Muro(Transform padre, Vector3 pos, Vector3 tam)
        {
            var o = new GameObject("Límite");
            o.transform.SetParent(padre, false);
            o.transform.localPosition = pos;
            o.AddComponent<BoxCollider>().size = tam;
            o.AddComponent<Superficie>().tipo = Superficie.Tipo.Roca;
        }

        // ------------------------------------------------------------ armas (prefabs que saca la muñeca)
        static void ModeloArma(string objeto, Transform padre, bool colisiones)
        {
            if (objeto == "Cuchillo crys")
            {
                // hoja lechosa y curva, hecha de dos tramos; mango oscuro
                Cilindro(padre, "Mango", new Vector3(0f, 0f, -0.06f), 0.018f, 0.12f, traje, new Vector3(90f, 0f, 0f), colisiones);
                var h1 = Bloque(padre, "Hoja", new Vector3(0f, 0f, 0.07f), new Vector3(0.012f, 0.04f, 0.14f), crys, colisiones);
                var h2 = Bloque(padre, "Punta", new Vector3(0f, 0.012f, 0.17f), new Vector3(0.01f, 0.028f, 0.08f), crys, colisiones);
                h2.transform.localRotation = Quaternion.Euler(-14f, 0f, 0f);
                h1.name = "Hoja";
            }
            else
            {
                Cilindro(padre, "Empuñadura", new Vector3(0f, 0f, -0.1f), 0.02f, 0.2f, traje, new Vector3(90f, 0f, 0f), colisiones);
                Bloque(padre, "Guarda", new Vector3(0f, 0f, 0f), new Vector3(0.14f, 0.025f, 0.03f), metal, colisiones);
                Bloque(padre, "Hoja", new Vector3(0f, 0f, 0.42f), new Vector3(0.012f, 0.045f, 0.8f), metal, colisiones);
            }
        }

        static Arma[] PrefabsDeArmas()
        {
            var lista = new List<Arma>();
            foreach (var objeto in new[] { "Cuchillo crys", "Espada" })
            {
                var o = new GameObject(objeto);
                ModeloArma(objeto, o.transform, true);
                var rb = o.AddComponent<Rigidbody>();
                rb.mass = objeto == "Espada" ? 1.2f : 0.3f;
                rb.interpolation = RigidbodyInterpolation.Interpolate;
                rb.collisionDetectionMode = CollisionDetectionMode.ContinuousSpeculative;
                o.AddComponent<Arma>().nombre = objeto;
                var t = TipoPorNombre("XRGrabInteractable");
                if (t != null) o.AddComponent(t);
                else Debug.LogWarning("Dune VR: no encuentro XRGrabInteractable; las armas no se podrán coger.");
                CapaRecursiva(o, CapaSinRayos);
                var p = PrefabUtility.SaveAsPrefabAsset(o, CarpetaPrefabs + "/" + Limpio(objeto) + ".prefab");
                UnityEngine.Object.DestroyImmediate(o);
                lista.Add(p.GetComponent<Arma>());
            }
            return lista.ToArray();
        }

        // ------------------------------------------------------------ NPC (6 de menos de 30)
        static void Npcs(Arma[] armas)
        {
            var g = Grupo("NPC");
            var puntos = Grupo("Puntos de rutina", g);
            Transform P(string n, Vector3 pos, float giro = 0f)
            {
                var t = new GameObject(n).transform;
                t.SetParent(puntos, false);
                t.localPosition = pos;
                t.localRotation = Quaternion.Euler(0f, giro, 0f);
                return t;
            }

            var mesa = P("Mesa de trabajo", new Vector3(-8f, 0f, -17f), 180f);
            var almacen = P("Almacén", new Vector3(-8.5f, 0f, -24.5f), 270f);
            var pasillo1 = P("Pasillo 1", new Vector3(-3f, 0f, -10f));
            var pasillo2 = P("Pasillo 2", new Vector3(3f, 0f, -33f));
            var pasillo3 = P("Pasillo 3", new Vector3(-4f, 0f, -33f));
            var entrenoA = P("Entreno A", new Vector3(3.2f, 0f, -22f), 90f);
            var entrenoB = P("Entreno B", new Vector3(5.2f, 0f, -22f), 270f);
            var guardia1 = P("Guardia 1", new Vector3(-1.5f, 0f, -1f));
            var guardia2 = P("Guardia 2", new Vector3(1.5f, 0f, -1f));

            // Todos son robots vestidos como su personaje (VestuariosDune). Siete de menos de 30.
            // Líneas PROVISIONALES de prototipo: enseñan los sistemas. Los diálogos definitivos están por escribir.
            var vestuarios = VestuariosDune.Crear();

            var chani = Npc(g, "Chani", new Vector3(-2f, 0f, -24f), vestuarios["Chani"]);
            Rutina(chani, (RutinaNPC.Accion.Esperar, null, 8f), (RutinaNPC.Accion.Caminar, pasillo1, 0f), (RutinaNPC.Accion.Esperar, null, 6f), (RutinaNPC.Accion.Caminar, pasillo3, 0f));
            Dialogo(chani, "Chani", null,
                "En la arena no camines con paso regular: el desierto lo oye.",
                "Avanza a tramos cortos y detente un instante. Rompe el ritmo.",
                "Correr sobre la arena es llamarlo. Si notas el temblor, sube a la roca.",
                "En la roca no puede seguirte.");

            var shishakli = Npc(g, "Shishakli", mesa.position, vestuarios["Shishakli"]);
            Rutina(shishakli, (RutinaNPC.Accion.Trabajar, mesa, 12f), (RutinaNPC.Accion.Caminar, almacen, 0f), (RutinaNPC.Accion.Trabajar, almacen, 8f));
            Dialogo(shishakli, "Shishakli", null,
                "El calor de fuera no perdona. Busca la sombra de la roca o un refugio.",
                "Hay un saliente de roca en el mar de dunas. Desde allí se ve el campo de especia.");

            var jamis = Npc(g, "Jamis", entrenoA.position, vestuarios["Jamis"]);
            var luchadora = Npc(g, "Luchadora fremen", entrenoB.position, vestuarios["Luchadora fremen"]);
            Rutina(jamis, (RutinaNPC.Accion.Entrenar, entrenoA, 10f), (RutinaNPC.Accion.Conversar, luchadora.transform, 7f));
            Rutina(luchadora, (RutinaNPC.Accion.Entrenar, entrenoB, 10f), (RutinaNPC.Accion.Conversar, jamis.transform, 7f));
            var espadaRegalo = (Arma)PrefabUtility.InstantiatePrefab(armas.First(a => a.nombre == "Espada"));
            espadaRegalo.name = "Espada de práctica (entrega)";
            espadaRegalo.gameObject.SetActive(false);
            Dialogo(jamis, "Jamis", espadaRegalo,
                "Practica con el muñeco antes de salir.",
                "Toma esta espada. Golpea con decisión.");

            var stilgar = Npc(g, "Stilgar", guardia1.position, vestuarios["Stilgar"]);
            Rutina(stilgar, (RutinaNPC.Accion.Caminar, guardia1, 0f), (RutinaNPC.Accion.Esperar, null, 5f), (RutinaNPC.Accion.Caminar, guardia2, 0f), (RutinaNPC.Accion.Esperar, null, 5f));
            Dialogo(stilgar, "Stilgar", null,
                "El cañón lleva al mar de dunas.",
                "Si se levanta una tormenta, vuelve o busca refugio.");

            var ramallo = Npc(g, "Reverenda Madre Ramallo", new Vector3(-3f, 0f, -34.6f), vestuarios["Reverenda Madre Ramallo"]);
            var banco = P("Banco", new Vector3(3f, 0f, -34.6f));
            Rutina(ramallo, (RutinaNPC.Accion.Esperar, null, 14f), (RutinaNPC.Accion.Caminar, banco, 0f), (RutinaNPC.Accion.Esperar, null, 10f), (RutinaNPC.Accion.Caminar, pasillo3, 0f));
            ramallo.GetComponent<RutinaNPC>().velocidad = 0.55f;   // anciana: camina despacio
            Dialogo(ramallo, "Reverenda Madre Ramallo", null,
                "El agua de la tribu es sagrada. No derrames ni una gota.",
                "El desierto pone a prueba a todos. También a ti.");

            var kynes = Npc(g, "Liet-Kynes", new Vector3(2f, 0f, 16f), vestuarios["Liet-Kynes"]);
            kynes.AddComponent<AcompananteNPC>();
        }

        /// <summary>NPC robot: el robot base del kit común con su vestuario, animado por código y con su rutina.</summary>
        static GameObject Npc(Transform padre, string nombre, Vector3 pos, Vestuario vestuario)
        {
            var n = Grupo(nombre, padre);
            n.localPosition = pos;
            n.gameObject.layer = CapaSinRayos;
            var cap = n.gameObject.AddComponent<CapsuleCollider>();
            cap.center = Vector3.up * 0.9f;
            cap.height = 1.8f;
            cap.radius = 0.3f;
            var robot = n.gameObject.AddComponent<RobotHumanoide>();
            robot.vestuario = vestuario;
            robot.Reconstruir();
            n.gameObject.AddComponent<AnimadorRobot>();
            n.gameObject.AddComponent<RutinaNPC>();
            return n.gameObject;
        }

        static void Rutina(GameObject npc, params (RutinaNPC.Accion accion, Transform objetivo, float segundos)[] pasos)
        {
            npc.GetComponent<RutinaNPC>().pasos = pasos.Select(p => new RutinaNPC.Paso { accion = p.accion, objetivo = p.objetivo, segundos = p.segundos }).ToArray();
        }

        static void Dialogo(GameObject npc, string nombre, Arma entrega, params string[] lineas)
        {
            var d = npc.AddComponent<DialogoNPC>();
            d.nombre = nombre;
            d.lineas = lineas;
            d.entrega = entrega;
            var b = Texto(npc.transform, nombre, new Vector3(0f, 2.15f, 0f), 0.07f, PaletaDune.TextoHUD, Quaternion.identity);
            d.bocadillo = b.GetComponent<TextMeshPro>();
            b.SetActive(false);
        }

        // ------------------------------------------------------------ sistemas
        static void Sistemas(Light sol, Dictionary<string, ZonaDune> zonas, Arma[] armas)
        {
            var s = new GameObject("Sistemas");
            s.transform.SetParent(raiz, false);
            s.AddComponent<JugadorVR>();
            s.AddComponent<GestorPartida>();
            var velo = MatTransparente(ShaderUnlit, Color.clear, null);
            velo.SetFloat("_ZTest", (float)CompareFunction.Always);   // el velo tapa todo, aunque haya algo a menos de 20 cm
            Guardar(velo, CarpetaMat + "/Velo.mat");
            s.AddComponent<VelaPantalla>().plantillaVelo = velo;
            s.AddComponent<Correr>();
            s.AddComponent<RuidoPisadas>();
            s.AddComponent<TrajeDestilador>();
            s.AddComponent<ExposicionCalor>().sol = sol;
            s.AddComponent<DeteccionPostura>();
            s.AddComponent<AmbienteDune>().sol = sol;

            var tormenta = s.AddComponent<TormentaArena>();
            var arenaPs = Particulas(s.transform, "Arena de la tormenta", Vector3.zero);
            var m = arenaPs.main;
            m.startLifetime = new ParticleSystem.MinMaxCurve(0.8f, 1.6f);
            m.startSpeed = new ParticleSystem.MinMaxCurve(14f, 22f);
            m.startSize = new ParticleSystem.MinMaxCurve(0.03f, 0.12f);
            m.startColor = new Color(PaletaDune.Arena.r, PaletaDune.Arena.g, PaletaDune.Arena.b, 0.55f);
            m.maxParticles = 1500;
            var sh = arenaPs.shape;
            sh.shapeType = ParticleSystemShapeType.Box;
            sh.scale = new Vector3(2f, 8f, 30f);
            sh.position = new Vector3(-15f, 2f, 0f);
            sh.rotation = new Vector3(0f, 90f, 0f);   // el viento sopla de oeste a este
            var em = arenaPs.emission;
            em.rateOverTime = 0f;
            var rend = arenaPs.GetComponent<ParticleSystemRenderer>();
            rend.renderMode = ParticleSystemRenderMode.Stretch;
            rend.velocityScale = 0.04f;
            rend.lengthScale = 2f;
            tormenta.arena = arenaPs;

            var obj = s.AddComponent<ObjetivosPrototipo>();
            obj.objetivos = new[]
            {
                new ObjetivosPrototipo.Objetivo { id = "prueba_canon", texto = "Atraviesa el cañón", zona = zonas["canon"] },
                new ObjetivosPrototipo.Objetivo { id = "prueba_refugio", texto = "Llega al refugio del desierto", zona = zonas["refugio"] },
                new ObjetivosPrototipo.Objetivo { id = "prueba_especia", texto = "Reúne 3 de especia en el campo", especia = 3 },
                new ObjetivosPrototipo.Objetivo { id = "prueba_vuelta", texto = "Vuelve a Sietch Tabr", zona = zonas["sietch"] },
            };

            Muneca(s.transform, armas);
            Gusano();
        }

        static void Muneca(Transform padre, Arma[] armas)
        {
            var d = new GameObject("Dispositivo de muñeca");
            d.transform.SetParent(padre, false);
            var dm = d.AddComponent<DispositivoMuneca>();
            dm.prefabs = armas;
            var panel = new GameObject("Pantalla");
            panel.transform.SetParent(d.transform, false);
            var fondo = GameObject.CreatePrimitive(PrimitiveType.Quad);
            fondo.name = "Fondo";
            UnityEngine.Object.DestroyImmediate(fondo.GetComponent<Collider>());
            fondo.transform.SetParent(panel.transform, false);
            fondo.transform.localScale = new Vector3(0.17f, 0.105f, 1f);
            var mf = MatTransparente(ShaderUnlit, PaletaDune.FondoHUD, null);
            Guardar(mf, CarpetaMat + "/Fondo_HUD.mat");
            fondo.GetComponent<MeshRenderer>().sharedMaterial = mf;
            var t = Texto(panel.transform, "", new Vector3(-0.08f, 0.048f, -0.001f), 0.0117f, PaletaDune.TextoHUD, Quaternion.identity);
            var tm = t.GetComponent<TextMeshPro>();
            tm.alignment = TextAlignmentOptions.TopLeft;
            tm.richText = true;
            dm.texto = tm;
            dm.panel = panel;
        }

        static void Gusano()
        {
            var w = new GameObject("Gusano de arena");
            w.transform.SetParent(raiz, false);
            w.transform.position = new Vector3(0f, -60f, 320f);
            var gus = w.AddComponent<GusanoArena>();
            gus.matPiel = MatMate("Piel del gusano", PaletaDune.Gusano, 0.15f);
            gus.matBoca = Mat("Garganta del gusano", PaletaDune.GusanoBoca, 0.5f);

            var polvo = Particulas(w.transform, "Polvo", Vector3.zero);
            var m = polvo.main;
            m.startLifetime = new ParticleSystem.MinMaxCurve(1.8f, 3f);
            m.startSpeed = new ParticleSystem.MinMaxCurve(4f, 10f);
            m.startSize = new ParticleSystem.MinMaxCurve(2f, 5f);
            m.startColor = new Color(PaletaDune.Arena.r, PaletaDune.Arena.g, PaletaDune.Arena.b, 0.45f);
            m.gravityModifier = 0.4f;
            m.maxParticles = 300;
            var sh = polvo.shape;
            sh.shapeType = ParticleSystemShapeType.Circle;
            sh.radius = 6f;
            sh.rotation = new Vector3(-90f, 0f, 0f);
            var em = polvo.emission;
            em.rateOverTime = 60f;
            em.enabled = false;
            gus.polvo = polvo;

            var a = new GameObject("Retumbo").AddComponent<AudioSource>();
            a.transform.SetParent(w.transform, false);
            a.loop = true;
            a.playOnAwake = false;
            a.spatialBlend = 1f;
            a.rolloffMode = AudioRolloffMode.Linear;
            a.minDistance = 15f;
            a.maxDistance = 220f;
            a.volume = 1f;
            gus.retumbo = a;
        }

        // ------------------------------------------------------------ zonas y refugios
        static ZonaDune Zona(string nombre, Vector3 centro, Vector3 tam, Color niebla, float densidad, Color ambiente, float sol, float viento, bool cubierta)
        {
            var o = new GameObject("Zona · " + nombre);
            o.transform.SetParent(raiz, false);
            o.transform.position = centro;
            o.AddComponent<BoxCollider>().size = tam;
            var z = o.AddComponent<ZonaDune>();
            z.nombre = nombre;
            z.niebla = niebla;
            z.densidadNiebla = densidad;
            z.ambiente = ambiente;
            z.intensidadSol = sol;
            z.volumenViento = viento;
            z.cubierta = cubierta;
            o.GetComponent<BoxCollider>().isTrigger = true;
            o.layer = CapaSinRayos;
            return z;
        }

        static Refugio Refugio(string nombre, Vector3 centro, Vector3 tam, Vector3 vuelta)
        {
            var o = new GameObject("Refugio · " + nombre);
            o.transform.SetParent(raiz, false);
            o.transform.position = centro;
            var c = o.AddComponent<BoxCollider>();
            c.size = tam;
            c.isTrigger = true;
            o.layer = CapaSinRayos;
            var r = o.AddComponent<Refugio>();
            r.nombre = nombre;
            var v = new GameObject("Punto de vuelta").transform;
            v.SetParent(o.transform, false);
            v.position = vuelta;
            r.puntoDeVuelta = v;
            return r;
        }

        // ------------------------------------------------------------ partículas (textura suave generada)
        static Material matParticula;

        static ParticleSystem Particulas(Transform padre, string nombre, Vector3 pos)
        {
            if (matParticula == null)
            {
                const int n = 64;
                var tex = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = "Mota suave", wrapMode = TextureWrapMode.Clamp };
                for (int y = 0; y < n; y++)
                    for (int x = 0; x < n; x++)
                    {
                        float d = Vector2.Distance(new Vector2(x, y), new Vector2(n / 2f - 0.5f, n / 2f - 0.5f)) / (n / 2f);
                        float a = Mathf.Clamp01(1f - d);
                        tex.SetPixel(x, y, new Color(1f, 1f, 1f, a * a));
                    }
                tex.Apply();
                Guardar(tex, CarpetaMat + "/Mota_suave.asset");
                matParticula = MatTransparente(ShaderParticulas, Color.white, tex);
                Guardar(matParticula, CarpetaMat + "/Particulas.mat");
            }
            var o = new GameObject(nombre);
            o.transform.SetParent(padre, false);
            o.transform.position = pos;
            var ps = o.AddComponent<ParticleSystem>();
            var main = ps.main;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            var r = o.GetComponent<ParticleSystemRenderer>();
            r.sharedMaterial = matParticula;
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            r.receiveShadows = false;
            return ps;
        }

        // ------------------------------------------------------------ piezas
        static float R(float a, float b) => a + (float)azar.NextDouble() * (b - a);

        static Transform Grupo(string nombre, Transform padre = null)
        {
            var t = new GameObject(nombre).transform;
            t.SetParent(padre != null ? padre : raiz, false);
            return t;
        }

        static GameObject Primitivo(PrimitiveType tipo, Transform padre, string nombre, Vector3 pos, Vector3 escala, Material m, bool sinColision = false)
        {
            var o = GameObject.CreatePrimitive(tipo);
            o.name = nombre;
            o.transform.SetParent(padre, false);
            o.transform.localPosition = pos;
            o.transform.localScale = escala;
            o.GetComponent<Renderer>().sharedMaterial = m;
            if (sinColision) UnityEngine.Object.DestroyImmediate(o.GetComponent<Collider>());
            return o;
        }

        /// <summary>Roca estática con su marca de superficie: sobre ella no se llama a los gusanos.</summary>
        static GameObject Roca(Transform padre, string nombre, Vector3 pos, Vector3 tam, Material m)
        {
            var o = Primitivo(PrimitiveType.Cube, padre, nombre, pos, tam, m);
            o.AddComponent<Superficie>().tipo = Superficie.Tipo.Roca;
            o.isStatic = true;
            return o;
        }

        static GameObject Bloque(Transform padre, string nombre, Vector3 pos, Vector3 tam, Material m, bool colision = true)
        {
            var o = Primitivo(PrimitiveType.Cube, padre, nombre, pos, tam, m, !colision);
            if (colision) o.AddComponent<Superficie>().tipo = Superficie.Tipo.Roca;
            return o;
        }

        static GameObject Cilindro(Transform padre, string nombre, Vector3 pos, float radio, float alto, Material m, Vector3? giro = null, bool colision = false)
        {
            var o = Primitivo(PrimitiveType.Cylinder, padre, nombre, pos, new Vector3(radio * 2f, alto / 2f, radio * 2f), m, !colision);
            if (giro.HasValue) o.transform.localRotation = Quaternion.Euler(giro.Value);
            if (colision && o.GetComponent<CapsuleCollider>() != null)
            {
                // el colisionador de cápsula del cilindro deja huecos: mejor una caja
                UnityEngine.Object.DestroyImmediate(o.GetComponent<CapsuleCollider>());
                o.AddComponent<BoxCollider>();
            }
            return o;
        }

        static void PuntoDeLuz(Transform padre, Vector3 pos, Color c, float intensidad, float alcance)
        {
            var l = new GameObject("Luz").AddComponent<Light>();
            l.transform.SetParent(padre, false);
            l.transform.localPosition = pos;
            l.type = LightType.Point;
            l.color = c;
            l.intensity = intensidad;
            l.range = alcance;
            l.shadows = LightShadows.None;
        }

        static GameObject Texto(Transform padre, string t, Vector3 pos, float tam, Color c, Quaternion rot)
        {
            // RectTransform desde el principio: TextMeshPro lo necesita y así no se pierde la posición
            var o = new GameObject("Rótulo " + t.Split('\n')[0], typeof(RectTransform));
            o.transform.SetParent(padre, false);
            o.transform.localPosition = pos;
            o.transform.localRotation = rot;
            // TextMeshPro en el mundo: nítido en VR y con su propio sombreador SDF (funciona en URP).
            // «tam» es la altura de línea en metros, como con el TextMesh de antes: fontSize = tam * 10.
            var tm = o.AddComponent<TextMeshPro>();
            tm.text = t;
            tm.fontSize = tam * 10f;
            tm.color = c;
            tm.alignment = TextAlignmentOptions.Center;
            tm.textWrappingMode = TextWrappingModes.NoWrap;
            tm.overflowMode = TextOverflowModes.Overflow;
            tm.rectTransform.sizeDelta = Vector2.zero;   // el texto se ancla en la posición del objeto
            var r = tm.GetComponent<MeshRenderer>();
            r.shadowCastingMode = ShadowCastingMode.Off;
            r.receiveShadows = false;
            return o;
        }

        static void CapaRecursiva(GameObject o, int capa)
        {
            o.layer = capa;
            foreach (Transform h in o.transform) CapaRecursiva(h.gameObject, capa);
        }

        // ------------------------------------------------------------ assets
        /// <summary>Material opaco URP/Lit (metal, crys, piel, emisivos).</summary>
        static Material Mat(string nombre, Color color, float lisura, float metalico = 0f, Color? emision = null, float intensidad = 1f)
            => Opaco(sombreador, nombre, color, lisura, metalico, emision, intensidad);

        /// <summary>Material opaco URP/Simple Lit (roca, arena, tela): sin reflejos especulares, más barato en Quest.</summary>
        static Material MatMate(string nombre, Color color, float lisura)
            => Opaco(sombreadorSimple, nombre, color, lisura, 0f, null, 1f);

        static Material Opaco(Shader shader, string nombre, Color color, float lisura, float metalico, Color? emision, float intensidad)
        {
            string ruta = CarpetaMat + "/" + Limpio(nombre) + ".mat";
            var m = AssetDatabase.LoadAssetAtPath<Material>(ruta);
            if (m != null && m.shader == shader) return m;
            if (m != null) AssetDatabase.DeleteAsset(ruta);   // material viejo (Standard u otro sombreador): se rehace
            m = new Material(shader);
            m.SetColor("_BaseColor", color);
            m.SetFloat("_Smoothness", lisura);
            if (m.HasProperty("_Metallic")) m.SetFloat("_Metallic", metalico);
            if (emision.HasValue)
            {
                m.EnableKeyword("_EMISSION");
                m.SetColor("_EmissionColor", emision.Value * intensidad);
            }
            // URP no tiene GI en tiempo real que aprovechar aquí: la emisión solo se ve, no ilumina
            m.globalIlluminationFlags = MaterialGlobalIlluminationFlags.EmissiveIsBlack;
            AssetDatabase.CreateAsset(m, ruta);
            return m;
        }

        /// <summary>Material URP transparente con mezcla alfa, sin escribir profundidad (HUD, velos, partículas).</summary>
        static Material MatTransparente(string shader, Color color, Texture textura)
        {
            var m = new Material(Shader.Find(shader));
            m.SetFloat("_Surface", 1f);   // transparente
            m.SetFloat("_Blend", 0f);     // alfa
            m.SetFloat("_SrcBlend", (float)BlendMode.SrcAlpha);
            m.SetFloat("_DstBlend", (float)BlendMode.OneMinusSrcAlpha);
            m.SetFloat("_SrcBlendAlpha", (float)BlendMode.One);
            m.SetFloat("_DstBlendAlpha", (float)BlendMode.OneMinusSrcAlpha);
            m.SetFloat("_ZWrite", 0f);
            m.EnableKeyword("_SURFACE_TYPE_TRANSPARENT");
            m.SetOverrideTag("RenderType", "Transparent");
            m.renderQueue = (int)RenderQueue.Transparent;
            m.SetColor("_BaseColor", color);
            if (textura != null) m.SetTexture("_BaseMap", textura);
            return m;
        }

        /// <summary>Crea o sustituye un asset (para poder reconstruir la escena varias veces).</summary>
        static void Guardar(UnityEngine.Object o, string ruta)
        {
            if (AssetDatabase.LoadAssetAtPath<UnityEngine.Object>(ruta) != null) AssetDatabase.DeleteAsset(ruta);
            AssetDatabase.CreateAsset(o, ruta);
        }

        static string Limpio(string s)
        {
            foreach (char c in Path.GetInvalidFileNameChars()) s = s.Replace(c, '_');
            return s.Replace(' ', '_');
        }

        static Type TipoPorNombre(string nombre)
        {
            foreach (var asm in AppDomain.CurrentDomain.GetAssemblies())
            {
                Type[] tipos;
                try { tipos = asm.GetTypes(); } catch { continue; }
                foreach (var t in tipos)
                    if (t.Name == nombre && typeof(Component).IsAssignableFrom(t)) return t;
            }
            return null;
        }
    }
}
