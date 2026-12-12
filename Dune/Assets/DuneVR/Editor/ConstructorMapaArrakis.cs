using System.Collections.Generic;
using System.Linq;
using KitComun;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Mapa completo de Arrakis (Dune/README.md, apartado 1): las ocho zonas y las tres bases.
    ///
    ///   Sietch Tabr (base Fremen) ........ (0, 0, -20), excavado en el macizo, con el cañón hacia el norte
    ///   Mar de dunas ..................... todo el terreno abierto, unos 2 x 2 km
    ///   Refugios del desierto ............ tres: (46, 160), (-240, 470) y (300, 700)
    ///   Campo de especia ................. el pequeño (-35, 235) y el grande con las instalaciones Harkonnen (-450, 780)
    ///   Cañones rocosos .................. el del sietch y los cañones del sur (-560, 140)
    ///   Arrakeen ......................... (450, 1120), con la residencia Atreides y la fortaleza Harkonnen
    ///   Zona de aterrizaje ............... al sur de Arrakeen, con ornithópteros
    ///   Muralla Escudo ................... cordillera al norte de Arrakeen; montañas en los bordes cierran el mapa
    ///
    /// Rendimiento Quest (72 fps en Quest 2): un solo Terrain con LOD propio (heightmap 1025, 3 capas, sin sombras
    /// propias), edificios estáticos (static batching y oclusión) con pocos materiales compartidos, LODGroup que
    /// oculta los grupos lejanos, niebla para cortar la distancia y cámara con plano lejano de 1500 m.
    /// </summary>
    public static partial class ConstructorDuneVR
    {
        // terreno: 2048 x 2048 m, del sietch (sur) a la Muralla Escudo (norte)
        const float TerrX0 = -1024f, TerrZ0 = -512f, TerrTam = 2048f, TerrY0 = -20f, TerrAlto = 200f;
        const int TerrRes = 1025, TerrAlfa = 512;

        public static readonly Vector3 CentroArrakeen = new Vector3(450f, 0f, 1120f);
        static readonly Vector3 CentroResidencia = CentroArrakeen + new Vector3(-110f, 0f, 40f);
        static readonly Vector3 CentroFortaleza = CentroArrakeen + new Vector3(120f, 0f, 70f);
        static readonly Vector3 CentroAterrizaje = CentroArrakeen + new Vector3(0f, 0f, -170f);
        static readonly Vector3 CentroInstalaciones = new Vector3(-450f, 0f, 780f);
        static readonly Vector3 CentroCanonesSur = new Vector3(-560f, 0f, 140f);
        static readonly Vector3 Refugio2 = new Vector3(-240f, 0f, 470f), Refugio3 = new Vector3(300f, 0f, 700f);

        static Terrain terreno;
        static Material piedra, piedraOscura, piedraHarkonnen, oxido, cristal, uniformeAtreides, lineaPista;
        static Dictionary<string, Vestuario> vestuariosCreados;

        /// <summary>Puntos de llegada del mapa de viaje y de inicio de cada facción.</summary>
        static readonly Dictionary<string, Transform> llegadas = new Dictionary<string, Transform>();

        // ------------------------------------------------------------ altura del mundo
        struct Llano { public Vector2 c; public float r0, r1, nivel; }

        static readonly Llano[] llanos =
        {
            new Llano { c = new Vector2(46f, 160f), r0 = 14f, r1 = 30f, nivel = -0.3f },                       // refugio 1
            new Llano { c = new Vector2(-35f, 235f), r0 = 18f, r1 = 34f, nivel = 0.5f },                       // campo de especia pequeño
            new Llano { c = new Vector2(-240f, 470f), r0 = 16f, r1 = 34f, nivel = 0f },                        // refugio 2
            new Llano { c = new Vector2(300f, 700f), r0 = 16f, r1 = 34f, nivel = 0f },                         // refugio 3
            new Llano { c = new Vector2(-450f, 780f), r0 = 95f, r1 = 150f, nivel = 0.6f },                     // instalaciones Harkonnen
            new Llano { c = new Vector2(450f, 1120f), r0 = 270f, r1 = 340f, nivel = 0f },                      // Arrakeen
            new Llano { c = new Vector2(-80f, 1180f), r0 = 150f, r1 = 250f, nivel = -5f },                    // cuenca Hagga, al pie de la Muralla Escudo
        };

        /// <summary>Altura del suelo de Arrakis en (x, z). Es la que se pinta en el Terrain y la que usan los objetos.</summary>
        public static float AlturaMundo(float x, float z)
        {
            // dunas: crestas largas y asimétricas
            float u = z * 0.13f + Mathf.PerlinNoise(x * 0.008f + 10f, z * 0.008f) * 3.2f + Mathf.Sin(x * 0.028f) * 0.9f;
            float cresta = Mathf.Pow(0.5f + 0.5f * Mathf.Sin(u), 2.2f);
            float grandes = Mathf.PerlinNoise(x * 0.003f + 70f, z * 0.003f + 5f);   // dunas grandes (draa) a escala de cientos de metros
            float h = (8f * cresta + 3.5f * Mathf.PerlinNoise(x * 0.02f, z * 0.02f + 30f)) * (0.7f + 0.8f * grandes) + 6f * grandes - 3.3f;

            // macizo del sietch y cañón: el suelo queda bajo los bloques de roca y los suelos de la sala (a -0,15 m)
            float dMacizo = DistanciaRect(x, z, -95f, 95f, -100f, 64f);
            h = Mathf.Lerp(-0.15f, h, Mathf.SmoothStep(0f, 1f, dMacizo / 42f));

            foreach (var l in llanos)
            {
                float d = Vector2.Distance(new Vector2(x, z), l.c);
                h = Mathf.Lerp(l.nivel, h, Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(l.r0, l.r1, d)));
            }

            // montañas: crestas afiladas (ruido "ridged")
            float r = 1f - Mathf.Abs(2f * Mathf.PerlinNoise(x * 0.005f + 3f, z * 0.005f + 9f) - 1f);
            r *= r;
            float muralla = Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(1290f, 1400f, z)) * Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(-420f, -200f, x));
            float borde = Mathf.Max(Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(860f, 990f, Mathf.Abs(x))),
                          Mathf.Max(Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(-380f, -480f, z)), Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(1380f, 1500f, z))));
            float montes = Mathf.Max(muralla, borde);
            h += montes * (35f + 95f * r);

            // cañones del sur: mesetas cortadas por gargantas
            float dSur = Vector2.Distance(new Vector2(x, z), new Vector2(CentroCanonesSur.x, CentroCanonesSur.z));
            float mSur = Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(260f, 170f, dSur));
            float rSur = 1f - Mathf.Abs(2f * Mathf.PerlinNoise(x * 0.012f + 50f, z * 0.012f) - 1f);
            h += mSur * 32f * Mathf.SmoothStep(0.4f, 0.62f, rSur);
            return h;
        }

        static float DistanciaRect(float x, float z, float x0, float x1, float z0, float z1)
        {
            float dx = Mathf.Max(x0 - x, 0f, x - x1), dz = Mathf.Max(z0 - z, 0f, z - z1);
            return Mathf.Sqrt(dx * dx + dz * dz);
        }

        /// <summary>Altura real del suelo (Terrain si ya existe), para posar objetos.</summary>
        static float Suelo(float x, float z) =>
            terreno != null ? terreno.SampleHeight(new Vector3(x, 0f, z)) + terreno.transform.position.y : AlturaMundo(x, z);

        static Vector3 EnSuelo(Vector3 p) => new Vector3(p.x, Suelo(p.x, p.z), p.z);

        // ------------------------------------------------------------ materiales del mapa
        static void MaterialesMapa()
        {
            piedra = MatMate("Caliza de Arrakeen", new Color(0.78f, 0.73f, 0.64f), 0.12f);
            piedraOscura = MatMate("Piedra de Arrakeen oscura", PaletaDune.PiedraArrakeenOscura, 0.1f);
            piedraHarkonnen = Mat("Piedra Harkonnen", PaletaDune.PiedraHarkonnen, 0.55f, 0.2f);
            oxido = Mat("Metal oxidado", PaletaDune.MetalOxidado, 0.25f, 0.5f);
            cristal = Mat("Cristal de cabina", PaletaDune.CristalCabina, 0.9f, 0.3f);
            uniformeAtreides = MatMate("Estandarte Atreides", PaletaDune.UniformeAtreides, 0.05f);
            lineaPista = Mat("Señal de pista", PaletaDune.LuzLampara, 0.4f, 0f, PaletaDune.LuzLampara, 1.4f);
        }

        static Material MaterialRayoCalido()
        {
            const string ruta = CarpetaMat + "/Rayo_calido.mat";
            // haz de polvo iluminado: muy tenue, para que se lea como luz y no como un cono sólido
            var m = MatTransparente(ShaderUnlit, new Color(1f, 0.74f, 0.42f, 0.07f), null);
            m.SetInt("_Cull", 0);
            Guardar(m, ruta);
            return m;
        }

        // ------------------------------------------------------------ terreno
        static void Terreno()
        {
            var datos = new TerrainData { heightmapResolution = TerrRes, alphamapResolution = TerrAlfa, baseMapResolution = 256 };
            datos.size = new Vector3(TerrTam, TerrAlto, TerrTam);
            var alturas = new float[TerrRes, TerrRes];
            float paso = TerrTam / (TerrRes - 1);
            for (int j = 0; j < TerrRes; j++)
                for (int i = 0; i < TerrRes; i++)
                    alturas[j, i] = Mathf.Clamp01((AlturaMundo(TerrX0 + i * paso, TerrZ0 + j * paso) - TerrY0) / TerrAlto);
            datos.SetHeights(0, 0, alturas);

            var arenaT = TexturasDune.Arena();
            var especiaT = TexturasDune.ArenaEspecia();
            var rocaT = TexturasDune.Roca();
            datos.terrainLayers = new[]
            {
                Capa("Capa_Arena", arenaT, 7f, 0.12f),
                Capa("Capa_ArenaEspecia", especiaT, 7f, 0.15f),
                Capa("Capa_Roca", rocaT, 14f, 0.08f),
            };

            // capas: roca en las pendientes, en el macizo y en las montañas; especia en los campos
            var alfa = new float[TerrAlfa, TerrAlfa, 3];
            float pasoA = TerrTam / TerrAlfa;
            for (int j = 0; j < TerrAlfa; j++)
                for (int i = 0; i < TerrAlfa; i++)
                {
                    float x = TerrX0 + (i + 0.5f) * pasoA, z = TerrZ0 + (j + 0.5f) * pasoA;
                    float pendiente = datos.GetSteepness((i + 0.5f) / TerrAlfa, (j + 0.5f) / TerrAlfa);
                    float rocaP = Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(24f, 34f, pendiente));
                    if (AlturaMundo(x, z) > 18f) rocaP = Mathf.Max(rocaP, Mathf.InverseLerp(18f, 24f, AlturaMundo(x, z)));
                    if (DistanciaRect(x, z, -95f, 95f, -100f, 64f) < 12f) rocaP = 1f;
                    float dEsp = Mathf.Min(Vector2.Distance(new Vector2(x, z), new Vector2(CentroEspecia.x, CentroEspecia.z)) / 26f,
                                           Vector2.Distance(new Vector2(x, z), new Vector2(CentroInstalaciones.x, CentroInstalaciones.z)) / 95f);
                    float especiaP = Mathf.SmoothStep(1f, 0f, Mathf.InverseLerp(0.75f, 1.05f, dEsp + Mathf.PerlinNoise(x * 0.05f, z * 0.05f) * 0.2f));
                    especiaP *= 1f - rocaP;
                    alfa[j, i, 2] = rocaP;
                    alfa[j, i, 1] = especiaP;
                    alfa[j, i, 0] = Mathf.Max(0f, 1f - rocaP - especiaP);
                }
            datos.SetAlphamaps(0, 0, alfa);
            Guardar(datos, CarpetaMallas + "/Terreno_Arrakis.asset");

            var go = Terrain.CreateTerrainGameObject(datos);
            go.name = "Terreno de Arrakis";
            go.transform.SetParent(raiz, false);
            go.transform.position = new Vector3(TerrX0, TerrY0, TerrZ0);
            terreno = go.GetComponent<Terrain>();
            var mt = new Material(Shader.Find("Universal Render Pipeline/Terrain/Lit"));
            Guardar(mt, CarpetaMat + "/Terreno.mat");
            terreno.materialTemplate = mt;
            terreno.heightmapPixelError = 6f;      // menos triángulos a lo lejos
            terreno.basemapDistance = 220f;         // más allá, una sola textura precalculada
            terreno.drawInstanced = true;
            terreno.shadowCastingMode = ShadowCastingMode.Off;
            terreno.drawTreesAndFoliage = false;
            terreno.allowAutoConnect = false;
            var sup = go.AddComponent<Superficie>();
            sup.tipo = Superficie.Tipo.Arena;
            sup.capaRoca = 2;
            GameObjectUtility.SetStaticEditorFlags(go, StaticEditorFlags.BatchingStatic | StaticEditorFlags.OccludeeStatic | StaticEditorFlags.ContributeGI);
        }

        static TerrainLayer Capa(string nombre, TexturasDune.Par t, float tam, float lisura)
        {
            var c = new TerrainLayer { diffuseTexture = t.color, normalMapTexture = t.normal, tileSize = new Vector2(tam, tam), smoothness = lisura, normalScale = 1f };
            Guardar(c, CarpetaMat + "/" + nombre + ".terrainlayer");
            return c;
        }

        // ------------------------------------------------------------ todo el mapa
        static void MapaArrakis(Dictionary<string, ZonaDune> zonas)
        {
            MaterialesMapa();
            Arrakeen(zonas);
            InstalacionesHarkonnen(zonas);
            CanonesDelSur(zonas);
            RefugioNatural("Refugio de las rocas negras", Refugio2, 18f, zonas);
            RefugioNatural("Refugio del paso norte", Refugio3, -35f, zonas);
            Llegada("Sietch Tabr", new Vector3(0f, 0f, -26f), 0f);
            Llegada("Refugio del desierto", CentroRefugio + new Vector3(0f, 0.3f, -3f), 0f);
            Llegada("Campo de especia", CentroEspecia + new Vector3(0f, 0f, -24f), 0f);
            zonas["dunas"] = Zona("Mar de dunas", new Vector3(0f, 60f, 500f), new Vector3(2000f, 200f, 2000f),
                PaletaDune.Neblina, 0.0022f, PaletaDune.Ambiente, 1.35f, 0.7f, false);
        }

        static Transform Llegada(string nombre, Vector3 pos, float giro)
        {
            var t = new GameObject("Llegada · " + nombre).transform;
            t.SetParent(raiz, false);
            t.position = EnSuelo(pos) + Vector3.up * 0.05f;
            t.rotation = Quaternion.Euler(0f, giro, 0f);
            llegadas[nombre] = t;
            return t;
        }

        /// <summary>Marca un grupo como estático (batching, oclusión) y le pone un LOD que lo oculta cuando ocupa poca pantalla.</summary>
        static void Estatico(Transform g, float ocultarPorDebajoDe = 0.015f)
        {
            foreach (var t in g.GetComponentsInChildren<Transform>(true))
                if (t.GetComponent<Renderer>() != null || t.GetComponent<Collider>() != null)
                    GameObjectUtility.SetStaticEditorFlags(t.gameObject, StaticEditorFlags.BatchingStatic | StaticEditorFlags.OccluderStatic
                                                                         | StaticEditorFlags.OccludeeStatic | StaticEditorFlags.ContributeGI);
            var rs = g.GetComponentsInChildren<Renderer>(true).Where(r => !(r is ParticleSystemRenderer) && r.GetComponent<TMPro.TMP_Text>() == null).ToArray();
            if (rs.Length == 0) return;
            var lod = g.gameObject.AddComponent<LODGroup>();
            lod.SetLODs(new[] { new LOD(ocultarPorDebajoDe, rs) });
            lod.RecalculateBounds();
        }

        static GameObject Edificio(Transform padre, string nombre, Vector3 pos, Vector3 tam, Material m, float giro = 0f)
        {
            var o = Roca(padre, nombre, pos + Vector3.up * tam.y / 2f, tam, m);
            o.transform.localRotation = Quaternion.Euler(0f, giro, 0f);
            return o;
        }

        static GameObject TorreTroncoconica(Transform padre, string nombre, Vector3 baseLocal,
            float radioBase, float radioSuperior, float alto, Material material)
        {
            string clave = "Torre_troncoconica_" + Mathf.RoundToInt(radioBase * 10f) + "_"
                + Mathf.RoundToInt(radioSuperior * 10f) + "_" + Mathf.RoundToInt(alto * 10f);
            return ObjetoMalla(padre, nombre,
                MallaDune(clave, () => MallasDune.TroncoCircular(radioBase, radioSuperior, alto, 12)),
                material, baseLocal);
        }

        static void Almenas(Transform padre, string nombre, Vector3 centro, float radio, float y, Material material, int cantidad = 8)
        {
            for (int i = 0; i < cantidad; i++)
            {
                float a = i * Mathf.PI * 2f / cantidad;
                var almena = Bloque(padre, nombre, centro + new Vector3(Mathf.Cos(a) * radio, y, Mathf.Sin(a) * radio),
                    new Vector3(0.95f, 1.15f, 0.95f), material, false);
                almena.transform.localRotation = Quaternion.Euler(0f, -a * Mathf.Rad2Deg, 0f);
            }
        }

        static GameObject Viga(Transform padre, string nombre, Vector3 a, Vector3 b, float grosor, Material material)
        {
            Vector3 delta = b - a;
            var viga = Bloque(padre, nombre, (a + b) * 0.5f,
                new Vector3(grosor, grosor, delta.magnitude), material, false);
            viga.transform.localRotation = Quaternion.LookRotation(delta.normalized);
            return viga;
        }

        static void ArcosGaleria(Transform padre, Vector3 centro, int cantidad, float radio, float paso, Material material)
        {
            string clave = "Arco_galeria_" + Mathf.RoundToInt(radio * 10f) + "_" + Mathf.RoundToInt(paso * 10f);
            var arco = MallaDune(clave, () => MallasDune.Arco(radio, 0.42f, 0.55f, 10));
            for (int i = 0; i < cantidad; i++)
            {
                float x = centro.x + (i - (cantidad - 1) * 0.5f) * paso;
                ObjetoMalla(padre, "Arco de galeria", arco, material, new Vector3(x, centro.y, centro.z));
            }
            for (int i = 0; i <= cantidad; i++)
            {
                float x = centro.x + (i - cantidad * 0.5f) * paso;
                Cilindro(padre, "Columna de galeria", new Vector3(x, centro.y * 0.5f, centro.z),
                    0.32f, centro.y, material, null, false);
            }
        }

        /// <summary>Monolito escalonado al estilo de Arrakeen: bloques que se estrechan hacia arriba.</summary>
        static void Zigurat(Transform padre, Vector3 pos, Vector3 tam, int pisos, Material m, float giro)
        {
            var g = Grupo("Zigurat", padre);
            g.localPosition = pos;
            g.localRotation = Quaternion.Euler(0f, giro, 0f);
            float y = 0f;
            for (int i = 0; i < pisos; i++)
            {
                float k = 1f - i * 0.22f;
                float alto = tam.y / pisos;
                Edificio(g, "Piso " + i, new Vector3(0f, y, 0f), new Vector3(tam.x * k, alto, tam.z * k), m);
                y += alto;
            }
        }

        // ------------------------------------------------------------ Arrakeen
        static void Arrakeen(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Arrakeen");
            g.position = CentroArrakeen;

            // muralla de la ciudad con la puerta al sur, hacia la zona de aterrizaje
            var muralla = Grupo("Muralla", g);
            const float radio = 235f;
            for (int i = 0; i < 28; i++)
            {
                float a = i / 28f * Mathf.PI * 2f;
                if (Mathf.Abs(Mathf.DeltaAngle(a * Mathf.Rad2Deg, 270f)) < 8f) continue;   // puerta sur
                var p = new Vector3(Mathf.Cos(a) * radio, 0f, Mathf.Sin(a) * radio);
                var s = Edificio(muralla, "Lienzo encalado", p, new Vector3(54f, 17f, 9f), piedra, -a * Mathf.Rad2Deg + 90f);
                s.transform.localPosition = p + Vector3.up * 8.5f;
                if (i % 4 == 0)
                    for (int j = -1; j <= 1; j++)
                        Bloque(muralla, "Almena de muralla", p + Quaternion.Euler(0f, -a * Mathf.Rad2Deg + 90f, 0f)
                            * new Vector3(0f, 17.5f, j * 2.4f),
                            new Vector3(2f, 1.2f, 1.3f), piedra, false);
            }
            foreach (float x in new[] { -16f, 16f })
            {
                TorreTroncoconica(muralla, "Torre de la puerta", new Vector3(x, 0f, -radio),
                    7f, 5f, 27f, piedra);
                Almenas(muralla, "Almena de torre", new Vector3(x, 0f, -radio), 5f, 27.1f, piedra);
            }
            Estatico(muralla, 0.004f);

            // calles de losa clara, separadas de las fachadas para conservar las rutas peatonales
            var barrios = Grupo("Distritos", g);
            Bloque(barrios, "Avenida norte sur", new Vector3(0f, 0.08f, 0f), new Vector3(7f, 0.16f, 440f), piedra, false);
            Bloque(barrios, "Avenida este oeste", new Vector3(0f, 0.08f, 0f), new Vector3(440f, 0.16f, 7f), piedra, false);
            for (int i = 0; i < 36; i++)
            {
                float a = R(0f, Mathf.PI * 2f), d = R(60f, 205f);
                var p = new Vector3(Mathf.Cos(a) * d, 0f, Mathf.Sin(a) * d);
                if (Mathf.Abs(p.x) < 12f || Mathf.Abs(p.z) < 12f) continue;                      // calles principales
                if ((p - (CentroResidencia - CentroArrakeen)).magnitude < 62f) continue;
                if ((p - (CentroFortaleza - CentroArrakeen)).magnitude < 66f) continue;
                var tam = new Vector3(R(14f, 26f), R(10f, 34f), R(14f, 26f));
                Material fachada = azar.NextDouble() < 0.78 ? piedra : piedraOscura;
                if (i % 5 == 0)
                {
                    Zigurat(barrios, p, tam, 3, fachada, R(-8f, 8f));
                }
                else
                {
                    var bloque = Edificio(barrios, "Casa de caliza", p, tam, fachada, R(-8f, 8f));
                    if (tam.y > 18f)
                    {
                        for (int lado = -1; lado <= 1; lado += 2)
                            Bloque(bloque.transform, "Ventana estrecha",
                                new Vector3(lado * tam.x * 0.24f, 0.08f, tam.z * 0.5f + 0.06f),
                                new Vector3(0.55f, Mathf.Min(5f, tam.y * 0.3f), 0.08f), piedraOscura, false);
                    }
                }
            }
            foreach (Transform b in barrios) Estatico(b, 0.01f);

            BaseAtreides(zonas);
            BaseHarkonnen(zonas);
            ZonaDeAterrizaje(zonas);

            zonas["arrakeen"] = Zona("Arrakeen", CentroArrakeen + Vector3.up * 30f, new Vector3(480f, 90f, 480f),
                PaletaDune.Neblina, 0.003f, PaletaDune.Ambiente, 1.3f, 0.4f, false);
        }

        /// <summary>Lo que tiene cada base (README, apartado 1): guardar, equipamiento, practicar con armas y viajar.</summary>
        static void MobiliarioDeBase(Transform g, Vector3 local, Material m)
        {
            var consola = Grupo("Consola de guardado", g);
            consola.localPosition = local + new Vector3(-6f, 0f, 0f);
            Bloque(consola, "Pie", new Vector3(0f, 0.5f, 0f), new Vector3(0.6f, 1f, 0.5f), m, true);
            var placa = Bloque(consola, "Placa", new Vector3(0f, 1.05f, 0f), new Vector3(0.5f, 0.06f, 0.4f), especia, false);
            var cg = consola.gameObject.AddComponent<ConsolaGuardado>();
            cg.punto = placa.transform;
            cg.radio = 0.4f;
            Texto(consola, "GUARDAR", new Vector3(0f, 1.6f, 0f), 0.25f, PaletaDune.TextoHUD, Quaternion.identity);
            cg.ayuda = Texto(consola, "Empuñadura: guardar partida", new Vector3(0f, 1.35f, 0f), 0.1f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
            cg.ayuda.SetActive(false);

            Puesto(g, "Cuchillo crys", local + new Vector3(2f, 0f, 0f));
            Puesto(g, "Espada", local + new Vector3(4.5f, 0f, 0f));
            Texto(g, "EQUIPO", local + new Vector3(3.25f, 2.3f, 0f), 0.25f, PaletaDune.TextoHUD, Quaternion.identity);

            var mesa = Grupo("Mesa de mapa", g);
            mesa.localPosition = local + new Vector3(-2f, 0f, 3f);
            mesasDeMapa.Add(mesa);
        }

        static readonly List<Transform> mesasDeMapa = new List<Transform>();

        static void BaseAtreides(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Residencia Atreides (base Atreides)");
            g.position = CentroResidencia;
            // gran edificio de piedra con un patio central abierto, puerta al sur
            Edificio(g, "Ala norte", new Vector3(0f, 0f, 26f), new Vector3(70f, 30f, 14f), piedra);
            Edificio(g, "Ala oeste", new Vector3(-29f, 0f, -2f), new Vector3(12f, 24f, 44f), piedra);
            Edificio(g, "Ala este", new Vector3(29f, 0f, -2f), new Vector3(12f, 24f, 44f), piedra);
            Edificio(g, "Frente O", new Vector3(-19f, 0f, -27f), new Vector3(30f, 16f, 8f), piedra);
            Edificio(g, "Frente E", new Vector3(19f, 0f, -27f), new Vector3(30f, 16f, 8f), piedra);
            Edificio(g, "Torre del duque", new Vector3(0f, 30f, 26f), new Vector3(24f, 22f, 12f), piedraOscura);
            Edificio(g, "Suelo del patio", new Vector3(0f, -0.2f, -1f), new Vector3(46f, 0.4f, 46f), piedraOscura);
            foreach (float x in new[] { -33f, 33f })
                foreach (float z in new[] { -27f, 28f })
                {
                    TorreTroncoconica(g, "Torre redonda", new Vector3(x, 0f, z), 5f, 3.8f, 25f, piedra);
                    Almenas(g, "Almena de residencia", new Vector3(x, 0f, z), 3.8f, 25.1f, piedra, 8);
                }
            ArcosGaleria(g, new Vector3(0f, 6f, -31f), 3, 2.4f, 5.5f, piedra);
            for (int i = 0; i < 4; i++)
            {
                float z = -17f + i * 10f;
                Bloque(g, "Ventana vertical oeste", new Vector3(-35.08f, 14f, z),
                    new Vector3(0.08f, 5.5f, 0.75f), piedraOscura, false);
                Bloque(g, "Ventana vertical este", new Vector3(35.08f, 14f, z),
                    new Vector3(0.08f, 5.5f, 0.75f), piedraOscura, false);
            }
            // estandartes verdes con el halcón (tela lisa, sin logotipos)
            for (int i = -1; i <= 1; i += 2)
            {
                var e = Bloque(g, "Estandarte", new Vector3(i * 10f, 10f, 18.9f), new Vector3(4f, 14f, 0.1f), uniformeAtreides, false);
                Bloque(e.transform, "Halcón", new Vector3(0f, 0.25f, -0.6f), new Vector3(0.35f, 0.08f, 1f), especia, false);
            }
            // fuente: el agua como lujo de la casa
            Cilindro(g, "Fuente", new Vector3(0f, 0.3f, 4f), 3f, 0.6f, piedra, null, true);
            Estatico(g, 0.006f);
            MobiliarioDeBase(g, new Vector3(-12f, 0f, 12f), piedraOscura);
            Muneco(g, new Vector3(14f, 0f, 8f));
            Texto(g, "RESIDENCIA ATREIDES", new Vector3(0f, 18f, 18.8f), 1.2f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
            var l = Llegada("Residencia Atreides", CentroResidencia + new Vector3(0f, 0f, -12f), 0f);
            zonas["atreides"] = Zona("Residencia Atreides", CentroResidencia + Vector3.up * 10f, new Vector3(70f, 40f, 62f),
                PaletaDune.Neblina, 0.003f, PaletaDune.Ambiente, 1.25f, 0.25f, false);
            ObjetivoBase("atreides", l);
        }

        static void BaseHarkonnen(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Fortaleza Harkonnen (base Harkonnen)");
            g.position = CentroFortaleza;
            // negra y angulosa: murallas inclinadas y una torre enorme
            Bloque(g, "Plataforma monolitica", new Vector3(0f, 0.28f, 0f), new Vector3(86f, 0.56f, 72f), piedraHarkonnen, false);
            Edificio(g, "Muro norte", new Vector3(0f, 0f, 30f), new Vector3(76f, 26f, 10f), piedraHarkonnen);
            Edificio(g, "Muro oeste", new Vector3(-34f, 0f, 0f), new Vector3(10f, 26f, 56f), piedraHarkonnen);
            Edificio(g, "Muro este", new Vector3(34f, 0f, 0f), new Vector3(10f, 26f, 56f), piedraHarkonnen);
            Edificio(g, "Muro sur O", new Vector3(-22f, 0f, -30f), new Vector3(28f, 22f, 8f), piedraHarkonnen);
            Edificio(g, "Muro sur E", new Vector3(22f, 0f, -30f), new Vector3(28f, 22f, 8f), piedraHarkonnen);
            var torre = Edificio(g, "Torre", new Vector3(18f, 0f, 22f), new Vector3(20f, 70f, 20f), piedraHarkonnen, 45f);
            Edificio(g, "Remate", new Vector3(18f, 70f, 22f), new Vector3(10f, 12f, 10f), piedraHarkonnen, 45f);
            Edificio(g, "Suelo del patio", new Vector3(0f, -0.2f, 0f), new Vector3(58f, 0.4f, 52f), piedraHarkonnen);
            Bloque(g, "Masa superior", new Vector3(-8f, 31f, 28f), new Vector3(54f, 18f, 18f), piedraHarkonnen, false);
            Bloque(g, "Remate escalonado", new Vector3(-8f, 43f, 30f), new Vector3(38f, 8f, 14f), piedraHarkonnen, false);
            for (int i = 0; i < 4; i++)
            {
                var a = Bloque(g, "Contrafuerte", new Vector3(-30f + i * 20f, 6f, 36f), new Vector3(3f, 14f, 4f), piedraHarkonnen, true);
                a.transform.localRotation = Quaternion.Euler(-20f, 0f, 0f);
            }
            // luces rojas frías de la fortaleza, pocas y sin sombras
            PuntoDeLuz(g, new Vector3(0f, 8f, 20f), PaletaDune.OjosHarkonnen, 2f, 26f);
            Estatico(g, 0.006f);
            MobiliarioDeBase(g, new Vector3(-14f, 0f, 14f), piedraHarkonnen);
            Muneco(g, new Vector3(-16f, 0f, -12f));
            Texto(g, "FORTALEZA HARKONNEN", new Vector3(0f, 20f, 24.8f), 1.2f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
            var l = Llegada("Fortaleza Harkonnen", CentroFortaleza + new Vector3(0f, 0f, -18f), 0f);
            zonas["harkonnen"] = Zona("Fortaleza Harkonnen", CentroFortaleza + Vector3.up * 14f, new Vector3(80f, 50f, 70f),
                new Color(0.40f, 0.33f, 0.28f), 0.006f, PaletaDune.Ambiente * 0.7f, 1.05f, 0.2f, false);
            ObjetivoBase("harkonnen", l);
        }

        static readonly Dictionary<string, Transform> inicios = new Dictionary<string, Transform>();
        static void ObjetivoBase(string faccion, Transform llegada) => inicios[faccion] = llegada;

        static void Muneco(Transform padre, Vector3 pos)
        {
            var muneco = Grupo("Muñeco de práctica", padre);
            muneco.localPosition = pos;
            Cilindro(muneco, "Base", new Vector3(0f, 0.1f, 0f), 0.4f, 0.2f, roca, null, true);
            var cuerpo = Grupo("Cuerpo", muneco);
            Cilindro(cuerpo, "Poste", new Vector3(0f, 0.8f, 0f), 0.08f, 1.6f, metal);
            Cilindro(cuerpo, "Saco", new Vector3(0f, 1.3f, 0f), 0.28f, 0.9f, capa, null, true);
            var col = muneco.gameObject.AddComponent<BoxCollider>();
            col.isTrigger = true;
            col.center = new Vector3(0f, 1.3f, 0f);
            col.size = new Vector3(0.7f, 1.1f, 0.7f);
            var mp = muneco.gameObject.AddComponent<MunecoPractica>();
            mp.cuerpo = cuerpo;
            mp.marcador = Texto(muneco, "Golpes: 0", new Vector3(0f, 2.2f, 0f), 0.12f, PaletaDune.TextoHUD, Quaternion.identity).GetComponent<TMPro.TextMeshPro>();
        }

        static void ZonaDeAterrizaje(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Zona de aterrizaje");
            g.position = CentroAterrizaje;
            Edificio(g, "Plataforma", new Vector3(0f, -0.3f, 0f), new Vector3(90f, 0.5f, 70f), piedraOscura);
            for (int i = -1; i <= 1; i++)
            {
                Bloque(g, "Señal", new Vector3(i * 26f, 0.22f, 0f), new Vector3(0.4f, 0.04f, 22f), lineaPista, false);
                Bloque(g, "Señal", new Vector3(i * 26f, 0.22f, 0f), new Vector3(22f, 0.04f, 0.4f), lineaPista, false);
            }
            Edificio(g, "Torre de control", new Vector3(52f, 0f, 20f), new Vector3(8f, 22f, 8f), piedra);
            Bloque(g, "Cristal de la torre", new Vector3(52f, 20f, 15.9f), new Vector3(7f, 2f, 0.2f), cristal, false);
            Edificio(g, "Hangar", new Vector3(-56f, 0f, 18f), new Vector3(26f, 14f, 30f), piedra);
            Estatico(g, 0.006f);
            Ornitoptero(g, new Vector3(-26f, 0.2f, 0f), 20f);
            Ornitoptero(g, new Vector3(0f, 0.2f, 0f), -10f);
            Ornitoptero(g, new Vector3(26f, 0.2f, 0f), 35f);
            Llegada("Zona de aterrizaje", CentroAterrizaje + new Vector3(0f, 0f, -28f), 0f);
            zonas["aterrizaje"] = Zona("Zona de aterrizaje", CentroAterrizaje + Vector3.up * 20f, new Vector3(130f, 60f, 100f),
                PaletaDune.Neblina, 0.0025f, PaletaDune.Ambiente, 1.35f, 0.8f, false);
        }

        /// <summary>Aeronave de transporte decorativa con fuselaje robusto y cuatro pares de alas finas.</summary>
        static void Ornitoptero(Transform padre, Vector3 pos, float giro)
        {
            var o = Grupo("Ornithóptero", padre);
            o.localPosition = pos;
            o.localRotation = Quaternion.Euler(0f, giro, 0f);
            ConstruirModeloOrnitoptero(o,
                MatMate("Aleacion clara de transporte", PaletaDune.ChasisAtreides, 0.28f),
                uniformeAtreides, false, null);
            o.Find("Fuselaje").gameObject.AddComponent<Superficie>().tipo = Superficie.Tipo.Roca;
            Estatico(o, 0.01f);
        }

        // ------------------------------------------------------------ instalaciones Harkonnen y campo de especia grande
        static void InstalacionesHarkonnen(Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo("Instalaciones Harkonnen (campo de especia)");
            g.position = EnSuelo(CentroInstalaciones);
            // puesto de control: búnker, dos torres y barrera
            var puesto = Grupo("Puesto de control", g);
            puesto.localPosition = new Vector3(0f, 0f, -120f);
            Edificio(puesto, "Búnker", new Vector3(-22f, 0f, 0f), new Vector3(16f, 7f, 12f), piedraHarkonnen);
            Edificio(puesto, "Torre O", new Vector3(-8f, 0f, 0f), new Vector3(4f, 14f, 4f), piedraHarkonnen);
            Edificio(puesto, "Torre E", new Vector3(8f, 0f, 0f), new Vector3(4f, 14f, 4f), piedraHarkonnen);
            Bloque(puesto, "Barrera", new Vector3(0f, 1.2f, 0f), new Vector3(12f, 0.25f, 0.25f), lineaPista, true);
            PuntoDeLuz(puesto, new Vector3(0f, 12f, 0f), PaletaDune.OjosHarkonnen, 1.5f, 20f);
            Estatico(puesto, 0.01f);

            // cosechadora: enorme, sobre orugas, con brazo de succión
            var c = Grupo("Cosechadora de especia", g);
            c.localPosition = new Vector3(18f, 0f, 20f);
            c.localRotation = Quaternion.Euler(0f, 25f, 0f);
            Edificio(c, "Oruga O", new Vector3(-13f, 0f, 0f), new Vector3(7f, 6f, 42f), metal);
            Edificio(c, "Oruga E", new Vector3(13f, 0f, 0f), new Vector3(7f, 6f, 42f), metal);
            for (int lado = -1; lado <= 1; lado += 2)
                foreach (float z in new[] { -14f, 14f })
                    Cilindro(c, "Rueda de oruga", new Vector3(lado * 16.3f, 3f, z),
                        2.5f, 1.2f, oxido, new Vector3(0f, 0f, 90f), false);

            Edificio(c, "Casco giratorio", new Vector3(0f, 7f, 0f), new Vector3(30f, 14f, 34f), oxido);
            Cilindro(c, "Corona de giro", new Vector3(0f, 14.5f, 0f), 10f, 2f, metal);
            Edificio(c, "Cabina", new Vector3(0f, 21f, 10f), new Vector3(12f, 7f, 11f), oxido);
            Bloque(c, "Cristal frontal", new Vector3(0f, 24f, 15.55f), new Vector3(8.5f, 2.4f, 0.15f), cristal, false);
            Bloque(c, "Cristal lateral", new Vector3(-6.1f, 24f, 10f), new Vector3(0.15f, 4.4f, 6f), cristal, false);

            Bloque(c, "Brazo contrapeso", new Vector3(0f, 14f, 17f), new Vector3(8f, 6f, 9f), oxido, false);
            Bloque(c, "Contrapeso", new Vector3(0f, 12f, 24f), new Vector3(14f, 9f, 8f), metal, false);

            // dos largueros y diagonales alternas forman una celosia de baja carga poligonal
            foreach (float x in new[] { -2.2f, 2.2f })
            {
                Viga(c, "Larguero de celosia", new Vector3(x, 15f, -20f), new Vector3(x, 20f, -52f), 0.38f, metal);
                Viga(c, "Larguero de celosia", new Vector3(x, 20f, -20f), new Vector3(x, 25f, -52f), 0.38f, oxido);
                for (int i = 0; i < 2; i++)
                {
                    float z = -21f - i * 10f;
                    Viga(c, "Diagonal de celosia", new Vector3(x, 15f, z), new Vector3(x, 25f, z - 10f), 0.22f, oxido);
                }
            }
            foreach (float z in new[] { -25f, -48f })
                Viga(c, "Travesano del brazo", new Vector3(-2.2f, 20f, z), new Vector3(2.2f, 20f, z), 0.24f, metal);

            Cilindro(c, "Rueda de cangilones", new Vector3(0f, 15f, -55f), 4.5f, 2f, metal,
                new Vector3(0f, 0f, 90f), false);
            // aro exterior y diez cangilones con la boca hacia fuera, como en las excavadoras de rueda reales
            Cilindro(c, "Aro de la rueda", new Vector3(0f, 15f, -55f), 5.1f, 1.2f, oxido, new Vector3(0f, 0f, 90f), false);
            for (int i = 0; i < 10; i++)
            {
                float a = i * Mathf.PI * 2f / 10f;
                var cangilon = Bloque(c, "Cangilon", new Vector3(0f, 15f + Mathf.Sin(a) * 5.2f, -55f + Mathf.Cos(a) * 5.2f),
                    new Vector3(2.4f, 1.2f, 1.6f), oxido, false);
                cangilon.transform.localRotation = Quaternion.Euler(a * Mathf.Rad2Deg, 0f, 0f);
            }

            Cilindro(c, "Mastil de cables", new Vector3(0f, 27f, 12f), 0.24f, 24f, metal);
            Viga(c, "Cable de retenida", new Vector3(-2f, 38f, 12f), new Vector3(-2.2f, 25f, -20f), 0.07f, metal);
            Viga(c, "Cable de retenida", new Vector3(2f, 38f, 12f), new Vector3(2.2f, 25f, -20f), 0.07f, metal);
            Bloque(c, "Plataforma de mantenimiento", new Vector3(0f, 17f, 9f), new Vector3(10f, 0.35f, 8f), metal, false);
            for (int i = 0; i < 3; i++)
                Bloque(c, "Escalon de acceso", new Vector3(-7f, 1.1f + i * 1.3f, 8f + i * 1.2f),
                    new Vector3(2.8f, 0.22f, 1.5f), metal, false);
            Estatico(c, 0.004f);
            var polvo = Particulas(c, "Polvo de la cosechadora", c.position + new Vector3(0f, 2f, -32f));
            var pm = polvo.main;
            pm.startLifetime = new ParticleSystem.MinMaxCurve(4f, 7f);
            pm.startSpeed = new ParticleSystem.MinMaxCurve(0.5f, 2f);
            pm.startSize = new ParticleSystem.MinMaxCurve(4f, 9f);
            pm.startColor = new Color(PaletaDune.ArenaZonaEspecia.r, PaletaDune.ArenaZonaEspecia.g, PaletaDune.ArenaZonaEspecia.b, 0.25f);
            pm.maxParticles = 40;
            var pe = polvo.emission;
            pe.rateOverTime = 6f;

            // ala de transporte (carryall) suspendida encima
            var ala = Grupo("Ala de transporte", g);
            ala.localPosition = new Vector3(10f, 62f, 30f);
            Edificio(ala, "Cuerpo", Vector3.zero, new Vector3(18f, 5f, 54f), metal);
            for (int i = -1; i <= 1; i += 2) Bloque(ala, "Ala", new Vector3(i * 20f, 3f, 0f), new Vector3(24f, 0.6f, 9f), metal, false);
            Estatico(ala, 0.004f);

            // depósitos de especia
            for (int i = 0; i < 8; i++)
            {
                float a = R(0f, Mathf.PI * 2f), d = R(30f, 80f);
                var p = CentroInstalaciones + new Vector3(Mathf.Cos(a) * d, 0f, Mathf.Sin(a) * d);
                Deposito(g, "Depósito de especia (Harkonnen) " + i, EnSuelo(p));
            }

            Llegada("Instalaciones Harkonnen", CentroInstalaciones + new Vector3(0f, 0f, -132f), 0f);
            zonas["instalaciones"] = Zona("Instalaciones Harkonnen", CentroInstalaciones + Vector3.up * 30f, new Vector3(200f, 120f, 280f),
                Color.Lerp(PaletaDune.Neblina, PaletaDune.Especia, 0.22f), 0.004f, PaletaDune.Ambiente, 1.3f, 0.7f, false);
        }

        static void Deposito(Transform padre, string nombre, Vector3 pos)
        {
            var d = Grupo(nombre, padre);
            d.position = pos;
            var visual = Grupo("Especia", d);
            for (int k = 0; k < 3; k++)
            {
                var s = Primitivo(PrimitiveType.Sphere, visual, "Grano", new Vector3(R(-0.15f, 0.15f), 0.05f, R(-0.15f, 0.15f)), new Vector3(R(0.18f, 0.3f), 0.1f, R(0.18f, 0.3f)), especia);
                Object.DestroyImmediate(s.GetComponent<Collider>());
            }
            var dep = d.gameObject.AddComponent<DepositoEspecia>();
            dep.visual = visual.gameObject;
            dep.punto = visual;
            dep.radio = 0.4f;
            dep.ayuda = Texto(d, "Empuñadura: recoger", new Vector3(0f, 0.5f, 0f), 0.08f, PaletaDune.TextoHUD, Quaternion.identity);
            dep.ayuda.SetActive(false);
        }

        // ------------------------------------------------------------ cañones del sur y refugios
        static void CanonesDelSur(Dictionary<string, ZonaDune> zonas)
        {
            // el relieve lo pone el terreno; aquí, rocas caídas y una cueva en la garganta
            var g = Grupo("Cañones del sur");
            for (int i = 0; i < 18; i++)
            {
                float a = R(0f, Mathf.PI * 2f), d = R(20f, 170f);
                var p = CentroCanonesSur + new Vector3(Mathf.Cos(a) * d, 0f, Mathf.Sin(a) * d);
                var b = Roca(g, "Roca caída", EnSuelo(p) + Vector3.up * 1.2f, new Vector3(R(3f, 8f), R(2.5f, 6f), R(3f, 8f)), azar.NextDouble() < 0.6 ? roca : rocaClara);
                b.transform.rotation = Quaternion.Euler(R(-10f, 10f), R(0f, 360f), R(-10f, 10f));
            }
            Estatico(g, 0.01f);
            Llegada("Cañones del sur", CentroCanonesSur + new Vector3(0f, 0f, 190f), 180f);
            zonas["canonesSur"] = Zona("Cañones del sur", CentroCanonesSur + Vector3.up * 30f, new Vector3(360f, 100f, 360f),
                PaletaDune.NeblinaCanon, 0.004f, PaletaDune.Ambiente * 0.85f, 1.2f, 0.45f, false);
        }

        static void RefugioNatural(string nombre, Vector3 centro, float giro, Dictionary<string, ZonaDune> zonas)
        {
            var g = Grupo(nombre);
            g.position = EnSuelo(centro);
            g.rotation = Quaternion.Euler(0f, giro, 0f);
            Roca(g, "Suelo de roca", new Vector3(0f, -0.15f, 0f), new Vector3(16f, 0.7f, 15f), rocaClara);
            var a = Roca(g, "Roca oeste", new Vector3(-6.5f, 4f, 0f), new Vector3(6f, 8.5f, 14f), roca);
            a.transform.localRotation = Quaternion.Euler(0f, 4f, 2f);
            var b = Roca(g, "Roca este", new Vector3(6.5f, 5f, -1f), new Vector3(7f, 10f, 12f), roca);
            b.transform.localRotation = Quaternion.Euler(0f, -6f, -2f);
            var techo = Roca(g, "Saliente", new Vector3(0f, 8.8f, 0f), new Vector3(19f, 2.6f, 15f), roca);
            techo.transform.localRotation = Quaternion.Euler(3f, 0f, 0f);
            Roca(g, "Estrato", new Vector3(1f, 11f, 0.5f), new Vector3(14f, 2f, 11f), rocaClara);
            Estatico(g, 0.008f);
            Refugio(nombre, g.position + Vector3.up * 3.5f, new Vector3(8f, 7f, 12f), g.position + Vector3.up * 0.25f);
            Llegada(nombre, g.position + g.rotation * new Vector3(0f, 0.3f, -3f), giro);
            zonas[nombre] = Zona(nombre, g.position + Vector3.up * 5f, new Vector3(22f, 14f, 20f),
                PaletaDune.Neblina, 0.004f, PaletaDune.Ambiente * 0.85f, 1.35f, 0.3f, false);
        }

        // ------------------------------------------------------------ NPC de las Casas (el total sigue por debajo de 30)
        static void NpcsCasas()
        {
            var v = vestuariosCreados;
            var g = Grupo("NPC de las Casas");
            var puntos = Grupo("Puntos de rutina (Casas)", g);
            Transform P(string n, Vector3 pos, float giro = 0f)
            {
                var t = new GameObject(n).transform;
                t.SetParent(puntos, false);
                t.position = EnSuelo(pos);
                t.rotation = Quaternion.Euler(0f, giro, 0f);
                return t;
            }

            // Residencia Atreides
            Vector3 ra = CentroResidencia;
            var entrenoA = P("Entreno Paul", ra + new Vector3(10f, 0f, -4f), 90f);
            var entrenoB = P("Entreno Gurney", ra + new Vector3(12f, 0f, -4f), 270f);
            var patio1 = P("Patio 1", ra + new Vector3(-8f, 0f, -14f));
            var patio2 = P("Patio 2", ra + new Vector3(8f, 0f, 12f));
            var guardia1 = P("Guardia puerta 1", ra + new Vector3(-4f, 0f, -24f), 180f);
            var guardia2 = P("Guardia puerta 2", ra + new Vector3(4f, 0f, -24f), 180f);
            var mesaThufir = P("Mesa de Thufir", ra + new Vector3(-16f, 0f, 4f), 270f);

            var paul = Npc(g, "Paul Atreides", entrenoA.position, v["Paul Atreides"]);
            var gurney = Npc(g, "Gurney Halleck", entrenoB.position, v["Gurney Halleck"]);
            Rutina(paul, (RutinaNPC.Accion.Entrenar, entrenoA, 12f), (RutinaNPC.Accion.Conversar, gurney.transform, 6f));
            Rutina(gurney, (RutinaNPC.Accion.Entrenar, entrenoB, 12f), (RutinaNPC.Accion.Conversar, paul.transform, 6f));
            Dialogo(paul, "Paul Atreides", null,
                "En Arrakis no se camina como en Caladan.",
                "Dicen que los Fremen se mueven sin ritmo sobre la arena. Quiero aprenderlo.");
            Dialogo(gurney, "Gurney Halleck", null,
                "El escudo para la hoja rápida. Ataca despacio y entrará.",
                "Practica con el muñeco antes de salir de la residencia.");

            var leto = Npc(g, "Duque Leto", patio1.position, v["Duque Leto"]);
            Rutina(leto, (RutinaNPC.Accion.Caminar, patio1, 0f), (RutinaNPC.Accion.Esperar, null, 6f), (RutinaNPC.Accion.Caminar, patio2, 0f), (RutinaNPC.Accion.Esperar, null, 6f));
            Dialogo(leto, "Duque Leto", null,
                "Arrakeen es ahora nuestra responsabilidad.",
                "Desde aquí se preparan las salidas al desierto. Consulta el mapa.");
            var jessica = Npc(g, "Lady Jessica", patio2.position + Vector3.right * 2f, v["Lady Jessica"]);
            Rutina(jessica, (RutinaNPC.Accion.Conversar, leto.transform, 9f), (RutinaNPC.Accion.Esperar, null, 7f));
            Dialogo(jessica, "Lady Jessica", null, "Observa antes de actuar. Arrakis enseña a quien sabe mirar.");
            var duncan = Npc(g, "Duncan Idaho", guardia1.position, v["Duncan Idaho"]);
            Rutina(duncan, (RutinaNPC.Accion.Caminar, guardia1, 0f), (RutinaNPC.Accion.Esperar, null, 5f), (RutinaNPC.Accion.Caminar, guardia2, 0f), (RutinaNPC.Accion.Esperar, null, 5f));
            Dialogo(duncan, "Duncan Idaho", null, "He estado con los Fremen. En el desierto, el agua y la sombra lo son todo.");
            var thufir = Npc(g, "Thufir Hawat", mesaThufir.position, v["Thufir Hawat"]);
            Rutina(thufir, (RutinaNPC.Accion.Trabajar, mesaThufir, 14f), (RutinaNPC.Accion.Esperar, null, 4f));
            Dialogo(thufir, "Thufir Hawat", null, "Los informes hablan de patrullas Harkonnen junto a los campos de especia.");

            // Fortaleza Harkonnen
            Vector3 fh = CentroFortaleza;
            var trono = P("Estrado", fh + new Vector3(0f, 0f, 16f), 180f);
            var pasoR1 = P("Ronda 1", fh + new Vector3(-14f, 0f, -14f));
            var pasoR2 = P("Ronda 2", fh + new Vector3(14f, 0f, -14f));
            var arena = P("Arena de Feyd", fh + new Vector3(-12f, 0f, 2f), 90f);
            var consolaP = P("Consola de Piter", fh + new Vector3(10f, 0f, 8f), 0f);

            var baron = Npc(g, "Barón Harkonnen", trono.position, v["Barón Harkonnen"]);
            var piter = Npc(g, "Piter de Vries", consolaP.position, v["Piter de Vries"]);
            Rutina(baron, (RutinaNPC.Accion.Esperar, null, 10f), (RutinaNPC.Accion.Conversar, piter.transform, 8f));
            baron.GetComponent<RutinaNPC>().velocidad = 0.5f;
            Dialogo(baron, "Barón Harkonnen", null, "La especia debe fluir. Todo lo demás es secundario.");
            Rutina(piter, (RutinaNPC.Accion.Trabajar, consolaP, 12f), (RutinaNPC.Accion.Conversar, baron.transform, 8f));
            Dialogo(piter, "Piter de Vries", null, "Cada movimiento en Arrakis tiene un precio. Yo llevo las cuentas.");
            var rabban = Npc(g, "Glossu Rabban", pasoR1.position, v["Glossu Rabban"]);
            Rutina(rabban, (RutinaNPC.Accion.Caminar, pasoR1, 0f), (RutinaNPC.Accion.Esperar, null, 4f), (RutinaNPC.Accion.Caminar, pasoR2, 0f), (RutinaNPC.Accion.Esperar, null, 4f));
            Dialogo(rabban, "Glossu Rabban", null, "Las cuotas de especia no se cumplen solas. A las instalaciones.");
            var feyd = Npc(g, "Feyd-Rautha", arena.position, v["Feyd-Rautha"]);
            Rutina(feyd, (RutinaNPC.Accion.Entrenar, arena, 15f), (RutinaNPC.Accion.Esperar, null, 3f));
            Dialogo(feyd, "Feyd-Rautha", null, "Coge un arma del soporte. Veamos qué sabes hacer con el muñeco.");

            // instalaciones: dos soldados de guardia y dos trabajadores
            Vector3 ci = EnSuelo(CentroInstalaciones);
            var barrera1 = P("Barrera O", ci + new Vector3(-4f, 0f, -117f), 180f);
            var barrera2 = P("Barrera E", ci + new Vector3(4f, 0f, -117f), 180f);
            var s1 = Npc(g, "Soldado Harkonnen", barrera1.position, v["Soldado Harkonnen"]);
            Rutina(s1, (RutinaNPC.Accion.Esperar, null, 8f), (RutinaNPC.Accion.Caminar, barrera2, 0f), (RutinaNPC.Accion.Esperar, null, 8f), (RutinaNPC.Accion.Caminar, barrera1, 0f));
            Dialogo(s1, "Soldado Harkonnen", null, "Zona de extracción. Nadie pasa sin permiso.");
            var s2 = Npc(g, "Soldado Harkonnen (torre)", barrera2.position + Vector3.right * 5f, v["Soldado Harkonnen"]);
            Rutina(s2, (RutinaNPC.Accion.Esperar, null, 20f));
            var maquina1 = P("Máquina 1", ci + new Vector3(-6f, 0f, -12f), 30f);
            var maquina2 = P("Máquina 2", ci + new Vector3(30f, 0f, -18f), 300f);
            var t1 = Npc(g, "Trabajador de especia", maquina1.position, v["Trabajador de especia"]);
            Rutina(t1, (RutinaNPC.Accion.Trabajar, maquina1, 12f), (RutinaNPC.Accion.Caminar, maquina2, 0f), (RutinaNPC.Accion.Trabajar, maquina2, 10f), (RutinaNPC.Accion.Caminar, maquina1, 0f));
            Dialogo(t1, "Trabajador de especia", null, "Cuando la cosechadora tiembla, hay que estar listos para salir. El gusano siempre viene.");
            var t2 = Npc(g, "Trabajadora de especia", maquina2.position + Vector3.forward * 3f, v["Trabajador de especia"]);
            Rutina(t2, (RutinaNPC.Accion.Trabajar, maquina2, 9f), (RutinaNPC.Accion.Conversar, t1.transform, 6f));
        }

        // ------------------------------------------------------------ viajes y punto de inicio
        static void ViajesEInicio(Transform sistemas)
        {
            var pi = sistemas.gameObject.AddComponent<PuntoInicio>();
            pi.fremen = llegadas["Sietch Tabr"];
            pi.atreides = llegadas["Residencia Atreides"];
            pi.harkonnen = llegadas["Fortaleza Harkonnen"];

            // la mesa del sietch está junto a la consola de guardado
            var mesaSietch = Grupo("Mesa de mapa", raiz.Find("Sietch Tabr"));
            mesaSietch.localPosition = new Vector3(-4f, 0f, -31f);
            mesasDeMapa.Insert(0, mesaSietch);

            string[] orden = { "Sietch Tabr", "Residencia Atreides", "Fortaleza Harkonnen", "Zona de aterrizaje", "Refugio del desierto",
                               "Campo de especia", "Refugio de las rocas negras", "Refugio del paso norte", "Instalaciones Harkonnen", "Cañones del sur" };
            foreach (var mesa in mesasDeMapa)
            {
                Bloque(mesa, "Pie", new Vector3(0f, 0.45f, 0f), new Vector3(0.5f, 0.9f, 0.5f), metal, true);
                var tablero = Bloque(mesa, "Tablero", new Vector3(0f, 0.93f, 0f), new Vector3(1.2f, 0.05f, 1.2f), rocaClara, true);
                var mv = mesa.gameObject.AddComponent<MapaViaje>();
                var lista = new List<MapaViaje.Destino>();
                foreach (var n in orden)
                {
                    var l = llegadas[n];
                    // posición en miniatura: el mapa de 2 km cabe en 1 m de tablero
                    float u = (l.position.x - TerrX0) / TerrTam - 0.5f, w = (l.position.z - TerrZ0) / TerrTam - 0.5f;
                    var marca = Primitivo(PrimitiveType.Cylinder, mesa, "Marca " + n, new Vector3(u, 0.97f, w), new Vector3(0.04f, 0.02f, 0.04f), especia, true);
                    lista.Add(new MapaViaje.Destino { nombre = n, marca = marca.transform, llegada = l });
                }
                mv.destinos = lista.ToArray();
                mv.rotulo = Texto(mesa, "MAPA DE ARRAKIS", new Vector3(0f, 1.45f, 0f), 0.1f, PaletaDune.TextoHUD, Quaternion.identity).GetComponent<TMPro.TextMeshPro>();
            }
        }
    }
}
