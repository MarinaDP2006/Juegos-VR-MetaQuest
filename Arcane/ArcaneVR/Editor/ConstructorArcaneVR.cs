using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace ArcaneVR.Herramientas
{
    /// <summary>
    /// Menú «Arcane VR › Construir el mundo»: levanta una escena nueva con Piltover arriba, el taller hextech,
    /// el ascensor y Zaun abajo, con su luz, su niebla y objetos que se pueden coger.
    /// Usa el XR Origin de la plantilla VR de Unity (XR Interaction Toolkit), así que el movimiento,
    /// el giro y el teletransporte vienen de serie.
    /// </summary>
    public static class ConstructorArcaneVR
    {
        const string Carpeta = "Assets/ArcaneVR";
        const string CarpetaMat = Carpeta + "/Materiales";
        const string RutaEscena = Carpeta + "/Escenas/ArcaneVR.unity";
        const float ZaunY = -30f;

        static Shader sombreador;
        static Transform raiz;
        static System.Random azar;

        [MenuItem("Arcane VR/Construir el mundo")]
        public static void Construir()
        {
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            azar = new System.Random(1210);
            Directory.CreateDirectory(CarpetaMat);
            Directory.CreateDirectory(Carpeta + "/Escenas");
            sombreador = Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard");

            Scene escena = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            raiz = new GameObject("Mundo Arcane").transform;

            Luz();
            Transform cabeza = Jugador(new Vector3(0f, 0f, -10f));
            Piltover();
            TallerHextech(new Vector3(0f, 0f, 22f));
            Ascensor(new Vector3(14f, 0f, -12f));
            Zaun();

            var ambiente = new GameObject("Ambiente por zonas").AddComponent<AmbienteZona>();
            ambiente.cabeza = cabeza;
            ambiente.sol = GameObject.Find("Sol de Piltover")?.GetComponent<Light>();

            EditorSceneManager.SaveScene(escena, RutaEscena);
            var lista = EditorBuildSettings.scenes.Where(s => s.path != RutaEscena).ToList();
            lista.Insert(0, new EditorBuildSettingsScene(RutaEscena, true));
            EditorBuildSettings.scenes = lista.ToArray();
            AssetDatabase.SaveAssets();
            Debug.Log("Arcane VR: mundo construido en " + RutaEscena + ". Dale a Play o a Build And Run.");
        }

        // ------------------------------------------------------------ jugador
        static Transform Jugador(Vector3 pos)
        {
            string guid = AssetDatabase.FindAssets("XR Origin (XR Rig) t:Prefab").FirstOrDefault();
            if (guid != null)
            {
                var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(AssetDatabase.GUIDToAssetPath(guid));
                var rig = (GameObject)PrefabUtility.InstantiatePrefab(prefab);
                rig.transform.position = pos;
                var cam = rig.GetComponentInChildren<Camera>();
                // el XR Interaction Toolkit necesita un Interaction Manager en la escena
                var gestor = TipoPorNombre("XRInteractionManager");
                if (gestor != null && UnityEngine.Object.FindObjectsByType(gestor, FindObjectsSortMode.None).Length == 0)
                    new GameObject("XR Interaction Manager").AddComponent(gestor);
                return cam != null ? cam.transform : rig.transform;
            }
            Debug.LogWarning("Arcane VR: no encuentro el prefab «XR Origin (XR Rig)». Crea el proyecto con la plantilla VR de Unity Hub. Pongo una cámara normal para que puedas ver la escena.");
            var c = new GameObject("Main Camera", typeof(Camera), typeof(AudioListener));
            c.tag = "MainCamera";
            c.transform.position = pos + Vector3.up * 1.65f;
            return c.transform;
        }

        // ------------------------------------------------------------ luz y cielo
        static void Luz()
        {
            var sol = new GameObject("Sol de Piltover").AddComponent<Light>();
            sol.type = LightType.Directional;
            sol.color = new Color(1f, 0.84f, 0.62f);
            sol.intensity = 1.2f;
            sol.shadows = LightShadows.Soft;
            sol.transform.rotation = Quaternion.Euler(32f, -40f, 0f);

            var cielo = new Material(Shader.Find("Skybox/Procedural"));
            cielo.SetFloat("_SunSize", 0.05f);
            cielo.SetFloat("_AtmosphereThickness", 1.4f);
            cielo.SetColor("_SkyTint", new Color(0.85f, 0.65f, 0.45f));
            cielo.SetColor("_GroundColor", new Color(0.2f, 0.28f, 0.22f));
            cielo.SetFloat("_Exposure", 1.1f);
            AssetDatabase.CreateAsset(cielo, CarpetaMat + "/Cielo.mat");
            RenderSettings.skybox = cielo;
            RenderSettings.sun = sol;
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.ExponentialSquared;
            RenderSettings.fogColor = new Color(0.95f, 0.78f, 0.55f);
            RenderSettings.fogDensity = 0.006f;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.75f, 0.62f, 0.48f);
        }

        // ------------------------------------------------------------ Piltover
        static void Piltover()
        {
            var g = Grupo("Piltover");
            var piedra = Mat("Piedra clara", new Color(0.86f, 0.8f, 0.68f), 0.25f);
            var marmol = Mat("Mármol", new Color(0.93f, 0.9f, 0.84f), 0.6f);
            var oro = Mat("Latón y oro", new Color(0.85f, 0.62f, 0.25f), 0.75f, 1f);
            var cobre = Mat("Cúpula de cobre", new Color(0.3f, 0.55f, 0.48f), 0.55f, 0.8f);
            var ventana = Mat("Ventana cálida", new Color(1f, 0.8f, 0.5f), 0.9f, 0f, new Color(1f, 0.75f, 0.4f), 2.5f);
            var hextech = Mat("Hextech", new Color(0.3f, 0.75f, 1f), 0.95f, 0f, new Color(0.25f, 0.7f, 1f), 6f);

            Suelo(g, "Plaza", new Vector3(0f, 0f, 0f), new Vector2(60f, 60f), piedra, true);
            // losas del centro y fuente
            Bloque(g, "Losa central", new Vector3(0f, 0.02f, 4f), new Vector3(14f, 0.04f, 14f), marmol);
            Cilindro(g, "Fuente", new Vector3(0f, 0.4f, 4f), 3.2f, 0.8f, marmol);
            Cilindro(g, "Agua", new Vector3(0f, 0.75f, 4f), 3f, 0.05f, Mat("Agua", new Color(0.2f, 0.5f, 0.65f), 0.95f, 0f, new Color(0.05f, 0.2f, 0.3f), 1f));
            Cilindro(g, "Pedestal", new Vector3(0f, 1.6f, 4f), 0.35f, 2.4f, oro);
            var anillo = Toro(g, "Anillo hextech", new Vector3(0f, 3.4f, 4f), 0.9f, oro);
            anillo.AddComponent<Girar>().eje = Vector3.forward;
            var cristal = Primitivo(PrimitiveType.Cube, g, "Cristal hextech", new Vector3(0f, 3.4f, 4f), new Vector3(0.45f, 0.8f, 0.45f), hextech);
            cristal.transform.rotation = Quaternion.Euler(0f, 45f, 35f);
            cristal.AddComponent<Girar>().gradosPorSegundo = 45f;
            cristal.AddComponent<Flotar>();
            PuntoDeLuz(g, new Vector3(0f, 3.4f, 4f), new Color(0.35f, 0.75f, 1f), 3f, 10f);

            // edificios: fachadas blancas con remates dorados, ventanas encendidas y cúpulas de cobre
            for (int i = 0; i < 14; i++)
            {
                float a = i / 14f * Mathf.PI * 2f;
                float r = 24f + (float)azar.NextDouble() * 4f;
                var pos = new Vector3(Mathf.Cos(a) * r, 0f, Mathf.Sin(a) * r + 2f);
                if (Vector3.Distance(pos, new Vector3(0f, 0f, 22f)) < 10f) continue;   // deja sitio al taller
                if (Vector3.Distance(pos, new Vector3(14f, 0f, -12f)) < 8f) continue;   // y al ascensor
                float alto = 10f + (float)azar.NextDouble() * 14f;
                var edificio = Grupo("Edificio " + i, g);
                edificio.position = pos;
                edificio.rotation = Quaternion.LookRotation(-new Vector3(pos.x, 0f, pos.z - 2f));
                Bloque(edificio, "Cuerpo", new Vector3(0f, alto / 2f, 0f), new Vector3(7f, alto, 7f), marmol, true);
                Bloque(edificio, "Cornisa", new Vector3(0f, alto + 0.2f, 0f), new Vector3(7.6f, 0.4f, 7.6f), oro);
                var cupula = Primitivo(PrimitiveType.Sphere, edificio, "Cúpula", new Vector3(0f, alto + 0.4f, 0f), new Vector3(5f, 4f, 5f), cobre);
                cupula.transform.localPosition = new Vector3(0f, alto + 0.4f, 0f);
                for (int piso = 0; piso < (int)(alto / 3.2f); piso++)
                    for (int v = -1; v <= 1; v++)
                        Bloque(edificio, "Ventana", new Vector3(v * 2f, 2f + piso * 3.2f, 3.52f), new Vector3(1.1f, 1.8f, 0.05f), ventana, false, false);
                Bloque(edificio, "Columna I", new Vector3(-3.3f, 3f, 3.6f), new Vector3(0.5f, 6f, 0.5f), oro, false);
                Bloque(edificio, "Columna D", new Vector3(3.3f, 3f, 3.6f), new Vector3(0.5f, 6f, 0.5f), oro, false);
            }

            // la torre del reloj
            var torre = Grupo("Torre del reloj", g);
            torre.position = new Vector3(-16f, 0f, 14f);
            Bloque(torre, "Torre", new Vector3(0f, 14f, 0f), new Vector3(5f, 28f, 5f), marmol, true);
            Primitivo(PrimitiveType.Sphere, torre, "Remate", new Vector3(0f, 29f, 0f), new Vector3(4.5f, 4.5f, 4.5f), cobre);
            Cilindro(torre, "Esfera del reloj", new Vector3(0f, 22f, -2.55f), 1.8f, 0.1f, Mat("Esfera", new Color(0.95f, 0.92f, 0.82f), 0.5f, 0f, new Color(1f, 0.9f, 0.7f), 1.2f), new Vector3(90f, 0f, 0f));
            var agujas = Grupo("Agujas", torre);
            agujas.localPosition = new Vector3(0f, 22f, -2.65f);
            Bloque(agujas, "Horaria", new Vector3(0f, 0.5f, 0f), new Vector3(0.12f, 1f, 0.05f), oro, false);
            Bloque(agujas, "Minutero", new Vector3(0f, 0.75f, 0f), new Vector3(0.08f, 1.5f, 0.05f), oro, false);
            agujas.gameObject.AddComponent<Girar>().eje = Vector3.forward;

            // farolas hextech
            for (int i = 0; i < 8; i++)
            {
                float a = i / 8f * Mathf.PI * 2f;
                var p = new Vector3(Mathf.Cos(a) * 11f, 0f, Mathf.Sin(a) * 11f + 4f);
                Cilindro(g, "Farola", p + Vector3.up * 1.8f, 0.09f, 3.6f, oro, null, true);
                var bola = Primitivo(PrimitiveType.Sphere, g, "Luz hextech", p + Vector3.up * 3.75f, Vector3.one * 0.35f, hextech);
                bola.AddComponent<Flotar>().altura = 0.04f;
                if (i % 2 == 0) PuntoDeLuz(g, p + Vector3.up * 3.7f, new Color(0.4f, 0.75f, 1f), 1.6f, 7f);
            }

            // cristales hextech que se pueden coger
            for (int i = 0; i < 5; i++)
            {
                var c = Primitivo(PrimitiveType.Cube, g, "Cristal suelto " + i, new Vector3(-2f + i, 1.1f, -3.5f), new Vector3(0.12f, 0.2f, 0.12f), hextech);
                Cogible(c);
            }
            Bloque(g, "Mesa de cristales", new Vector3(0f, 0.5f, -3.5f), new Vector3(5.5f, 1f, 1f), oro, true);

            // barandilla del borde, desde la que se ve la grieta hacia Zaun
            for (int i = 0; i < 12; i++)
                Cilindro(g, "Barandilla", new Vector3(-29.5f, 0.6f, -20f + i * 3.5f), 0.06f, 1.2f, oro, null, true);
            Texto(g, "PILTOVER", new Vector3(0f, 7f, 14f), 1.6f, new Color(0.95f, 0.75f, 0.35f));
        }

        // ------------------------------------------------------------ el taller hextech
        static void TallerHextech(Vector3 centro)
        {
            var g = Grupo("Taller hextech");
            g.position = centro;
            var madera = Mat("Madera oscura", new Color(0.28f, 0.16f, 0.09f), 0.45f);
            var oro = Mat("Latón y oro", new Color(0.85f, 0.62f, 0.25f), 0.75f, 1f);
            var pizarra = Mat("Pizarra", new Color(0.08f, 0.12f, 0.1f), 0.2f);
            var plano = Mat("Planos", new Color(0.2f, 0.4f, 0.7f), 0.3f, 0f, new Color(0.3f, 0.55f, 1f), 1.2f);
            var hextech = Mat("Hextech", new Color(0.3f, 0.75f, 1f), 0.95f, 0f, new Color(0.25f, 0.7f, 1f), 6f);

            Suelo(g, "Suelo del taller", Vector3.zero, new Vector2(14f, 12f), madera, true);
            Bloque(g, "Pared fondo", new Vector3(0f, 3f, 6f), new Vector3(14f, 6f, 0.3f), madera, true);
            Bloque(g, "Pared izquierda", new Vector3(-7f, 3f, 0f), new Vector3(0.3f, 6f, 12f), madera, true);
            Bloque(g, "Pared derecha", new Vector3(7f, 3f, 0f), new Vector3(0.3f, 6f, 12f), madera, true);
            Bloque(g, "Fachada izq", new Vector3(-4.5f, 3f, -6f), new Vector3(5f, 6f, 0.3f), madera, true);
            Bloque(g, "Fachada der", new Vector3(4.5f, 3f, -6f), new Vector3(5f, 6f, 0.3f), madera, true);
            Bloque(g, "Dintel", new Vector3(0f, 5f, -6f), new Vector3(4f, 2f, 0.3f), madera, true);
            Bloque(g, "Techo", new Vector3(0f, 6.1f, 0f), new Vector3(14.4f, 0.2f, 12.4f), madera);

            // engranajes que giran en la pared del fondo
            for (int i = 0; i < 5; i++)
            {
                float r = 0.6f + i * 0.25f;
                var e = Cilindro(g, "Engranaje " + i, new Vector3(-5f + i * 2.4f, 3.5f + (i % 2) * 0.8f, 5.8f), r, 0.12f, oro, new Vector3(90f, 0f, 0f));
                e.AddComponent<Girar>().gradosPorSegundo = (i % 2 == 0 ? 25f : -35f) / r;
                for (int d = 0; d < 10; d++)
                {
                    float a = d / 10f * 360f;
                    var diente = Primitivo(PrimitiveType.Cube, e.transform, "Diente", Vector3.zero, new Vector3(0.18f, 0.3f, 0.25f), oro);
                    diente.transform.localPosition = Quaternion.Euler(0f, a, 0f) * Vector3.forward * 0.5f;
                    diente.transform.localRotation = Quaternion.Euler(0f, a, 0f);
                    diente.transform.localScale = new Vector3(0.18f / r, 1f, 0.25f / r);
                }
            }

            // banco de trabajo con planos y el núcleo hextech en su anillo
            Bloque(g, "Banco", new Vector3(0f, 0.9f, 2.5f), new Vector3(5f, 0.1f, 1.6f), madera, true);
            for (int i = 0; i < 4; i++)
                Bloque(g, "Pata", new Vector3(i < 2 ? -2.3f : 2.3f, 0.45f, i % 2 == 0 ? 1.85f : 3.15f), new Vector3(0.12f, 0.9f, 0.12f), madera);
            Bloque(g, "Plano 1", new Vector3(-1.2f, 0.96f, 2.4f), new Vector3(1.4f, 0.01f, 1f), plano, false, false);
            Bloque(g, "Plano 2", new Vector3(1.4f, 0.96f, 2.6f), new Vector3(1.2f, 0.01f, 0.9f), plano, false, false);
            var anillo = Toro(g, "Anillo del núcleo", new Vector3(0f, 1.9f, 2.5f), 0.55f, oro);
            anillo.AddComponent<Girar>().eje = Vector3.right;
            var nucleo = Primitivo(PrimitiveType.Sphere, g, "Núcleo hextech", new Vector3(0f, 1.9f, 2.5f), Vector3.one * 0.35f, hextech);
            nucleo.AddComponent<Flotar>().altura = 0.05f;
            PuntoDeLuz(g, new Vector3(0f, 2f, 2.5f), new Color(0.35f, 0.75f, 1f), 3f, 9f);
            PuntoDeLuz(g, new Vector3(0f, 5.2f, -1f), new Color(1f, 0.8f, 0.55f), 1.6f, 12f);

            // pizarra con fórmulas y herramientas que se pueden coger
            Bloque(g, "Pizarra", new Vector3(-6.8f, 2.6f, 1f), new Vector3(0.1f, 2f, 3.6f), pizarra);
            Texto(g, "HEX = ?\nCRISTAL + RUNA", new Vector3(-6.7f, 2.8f, 1f), 0.35f, new Color(0.9f, 0.9f, 0.85f), Quaternion.Euler(0f, 90f, 0f));
            var llave = Primitivo(PrimitiveType.Cube, g, "Llave inglesa", new Vector3(2f, 1.05f, 2.2f), new Vector3(0.4f, 0.04f, 0.08f), oro);
            Cogible(llave);
            var lupa = Primitivo(PrimitiveType.Cylinder, g, "Lupa", new Vector3(-2f, 1.05f, 2.2f), new Vector3(0.15f, 0.01f, 0.15f), oro);
            Cogible(lupa);
            Texto(g, "TALLER HEXTECH", new Vector3(0f, 6.6f, -6.2f), 0.6f, new Color(0.95f, 0.75f, 0.35f), Quaternion.Euler(0f, 180f, 0f));
        }

        // ------------------------------------------------------------ ascensor
        static void Ascensor(Vector3 pos)
        {
            var g = Grupo("Ascensor a Zaun");
            var oro = Mat("Latón y oro", new Color(0.85f, 0.62f, 0.25f), 0.75f, 1f);
            var hierro = Mat("Hierro", new Color(0.18f, 0.18f, 0.2f), 0.4f, 0.9f);
            var plataforma = Grupo("Plataforma", g);
            plataforma.position = pos;
            Bloque(plataforma, "Suelo", new Vector3(0f, -0.05f, 0f), new Vector3(4f, 0.1f, 4f), hierro, true, true, true);
            for (int i = 0; i < 4; i++)
                Cilindro(plataforma, "Barandilla", new Vector3(i < 2 ? -1.9f : 1.9f, 0.55f, i % 2 == 0 ? -1.9f : 1.9f), 0.05f, 1.1f, oro);
            var asc = plataforma.gameObject.AddComponent<ArcaneVR.Ascensor>();
            asc.alturaArriba = pos.y;
            asc.alturaAbajo = ZaunY;
            // el hueco: guías verticales que bajan hasta Zaun
            for (int i = 0; i < 4; i++)
                Cilindro(g, "Guía", new Vector3(pos.x + (i < 2 ? -2.3f : 2.3f), (pos.y + ZaunY) / 2f + 3f, pos.z + (i % 2 == 0 ? -2.3f : 2.3f)), 0.12f, Mathf.Abs(ZaunY) + 8f, hierro);
            Texto(g, "Súbete y espera: baja a Zaun", pos + new Vector3(0f, 3f, -2.4f), 0.3f, new Color(1f, 0.85f, 0.5f), Quaternion.Euler(0f, 0f, 0f));
            Texto(g, "Súbete y espera: sube a Piltover", new Vector3(pos.x, ZaunY + 3f, pos.z - 2.4f), 0.3f, new Color(0.5f, 1f, 0.7f));
        }

        // ------------------------------------------------------------ Zaun
        static void Zaun()
        {
            var g = Grupo("Zaun");
            var suelo = Mat("Rejilla de Zaun", new Color(0.12f, 0.12f, 0.12f), 0.55f, 0.6f);
            var oxido = Mat("Óxido", new Color(0.35f, 0.18f, 0.1f), 0.2f, 0.4f);
            var ladrillo = Mat("Ladrillo sucio", new Color(0.28f, 0.2f, 0.18f), 0.15f);
            var tuberia = Mat("Tubería", new Color(0.3f, 0.3f, 0.28f), 0.5f, 0.8f);
            var quimico = Mat("Química verde", new Color(0.3f, 1f, 0.4f), 0.9f, 0f, new Color(0.25f, 1f, 0.35f), 5f);
            Color[] neones = { new Color(1f, 0.2f, 0.7f), new Color(0.2f, 0.9f, 1f), new Color(0.6f, 0.3f, 1f), new Color(0.3f, 1f, 0.5f) };

            Suelo(g, "Calles de Zaun", new Vector3(0f, ZaunY, 0f), new Vector2(60f, 60f), suelo, true);
            // edificios apilados, torcidos, con pasarelas
            for (int i = 0; i < 26; i++)
            {
                float x = -26f + (i % 7) * 8.5f + (float)azar.NextDouble() * 2f;
                float z = -24f + (i / 7) * 13f + (float)azar.NextDouble() * 3f;
                var p = new Vector3(x, ZaunY, z);
                if (Vector3.Distance(p, new Vector3(14f, ZaunY, -12f)) < 6f || Mathf.Abs(x) < 3f) continue;
                float alto = 6f + (float)azar.NextDouble() * 12f;
                var e = Bloque(g, "Casa " + i, p + new Vector3(0f, alto / 2f, 0f), new Vector3(5f + (float)azar.NextDouble() * 2f, alto, 5f), i % 3 == 0 ? oxido : ladrillo, true);
                e.transform.rotation = Quaternion.Euler(0f, (float)azar.NextDouble() * 20f - 10f, (float)azar.NextDouble() * 4f - 2f);
                // neón en la fachada que parpadea
                Color c = neones[i % neones.Length];
                var matNeon = Mat("Neón " + (i % neones.Length), c, 0.9f, 0f, c, 4f);
                var neon = Bloque(g, "Neón", p + new Vector3(0f, 2.5f + (float)azar.NextDouble() * 3f, -2.6f), new Vector3(2.5f, 0.15f, 0.08f), matNeon, false, false);
                var par = neon.AddComponent<Parpadeo>();
                par.neon = neon.GetComponent<Renderer>();
                par.color = c;
                if (i % 3 == 0)
                {
                    par.luz = PuntoDeLuz(g, neon.transform.position + Vector3.back * 0.6f, c, 1.8f, 7f);
                }
            }
            // tuberías por todas partes
            for (int i = 0; i < 18; i++)
            {
                var p = new Vector3(-28f + (float)azar.NextDouble() * 56f, ZaunY + 3f + (float)azar.NextDouble() * 10f, -26f + (float)azar.NextDouble() * 52f);
                var t = Cilindro(g, "Tubería", p, 0.25f + (float)azar.NextDouble() * 0.3f, 14f + (float)azar.NextDouble() * 20f, tuberia, new Vector3(90f, (float)azar.NextDouble() * 180f, 0f));
                t.transform.rotation = Quaternion.Euler(0f, (float)azar.NextDouble() * 180f, 90f);
            }
            // tanques de química que brillan
            for (int i = 0; i < 6; i++)
            {
                var p = new Vector3(-10f + i * 4f, ZaunY, 14f + (i % 2) * 3f);
                Cilindro(g, "Tanque", p + Vector3.up * 1.5f, 1f, 3f, Mat("Cristal del tanque", new Color(0.2f, 0.6f, 0.3f), 0.95f, 0f, new Color(0.15f, 0.6f, 0.2f), 1.5f), null, true);
                Cilindro(g, "Química", p + Vector3.up * 1.2f, 0.85f, 2.2f, quimico);
                Cilindro(g, "Aro", p + Vector3.up * 3.05f, 1.05f, 0.12f, tuberia);
                if (i % 2 == 0) PuntoDeLuz(g, p + Vector3.up * 2f, new Color(0.3f, 1f, 0.4f), 2.2f, 8f);
            }
            // botes de pintura y llaves que se pueden coger, para dejar tu firma en Zaun
            for (int i = 0; i < 6; i++)
            {
                Color c = neones[i % neones.Length];
                var bote = Primitivo(PrimitiveType.Cylinder, g, "Bote de pintura " + i, new Vector3(-3f + i * 1.2f, ZaunY + 1.05f, -4f), new Vector3(0.08f, 0.12f, 0.08f), Mat("Bote " + (i % neones.Length), c, 0.6f, 0.2f, c, 0.6f));
                Cogible(bote);
            }
            Bloque(g, "Caja de madera", new Vector3(0f, ZaunY + 0.5f, -4f), new Vector3(8f, 1f, 1.2f), oxido, true);
            // manchas de color en las paredes, como grafitis
            for (int i = 0; i < 20; i++)
            {
                Color c = neones[i % neones.Length];
                var q = Primitivo(PrimitiveType.Quad, g, "Grafiti", new Vector3(-25f + (float)azar.NextDouble() * 50f, ZaunY + 1f + (float)azar.NextDouble() * 3f, -21.4f), new Vector3(1.5f + (float)azar.NextDouble() * 2f, 1f + (float)azar.NextDouble(), 1f), Mat("Pintura " + (i % neones.Length), c, 0.3f, 0f, c, 1.2f));
                UnityEngine.Object.DestroyImmediate(q.GetComponent<Collider>());
            }
            Bloque(g, "Muro del fondo", new Vector3(0f, ZaunY + 10f, -22f), new Vector3(60f, 20f, 1f), ladrillo, true);
            Texto(g, "ZAUN", new Vector3(0f, ZaunY + 8f, -21.3f), 1.8f, new Color(0.4f, 1f, 0.6f));
        }

        // ------------------------------------------------------------ piezas
        static Transform Grupo(string nombre, Transform padre = null)
        {
            var t = new GameObject(nombre).transform;
            t.SetParent(padre != null ? padre : raiz, false);
            return t;
        }

        static GameObject Primitivo(PrimitiveType tipo, Transform padre, string nombre, Vector3 pos, Vector3 escala, Material m)
        {
            var o = GameObject.CreatePrimitive(tipo);
            o.name = nombre;
            o.transform.SetParent(padre, false);
            o.transform.position = padre.TransformPoint(pos);
            o.transform.localScale = escala;
            o.GetComponent<Renderer>().sharedMaterial = m;
            return o;
        }

        static GameObject Bloque(Transform padre, string nombre, Vector3 pos, Vector3 tam, Material m, bool solido = false, bool sombra = true, bool teletransporte = false)
        {
            var o = Primitivo(PrimitiveType.Cube, padre, nombre, pos, tam, m);
            o.transform.localPosition = pos;
            var r = o.GetComponent<Renderer>();
            r.shadowCastingMode = sombra ? UnityEngine.Rendering.ShadowCastingMode.On : UnityEngine.Rendering.ShadowCastingMode.Off;
            if (!solido && !teletransporte) UnityEngine.Object.DestroyImmediate(o.GetComponent<Collider>());
            if (teletransporte) Teletransporte(o);
            o.isStatic = !teletransporte && o.GetComponent<MonoBehaviour>() == null;
            return o;
        }

        static GameObject Cilindro(Transform padre, string nombre, Vector3 pos, float radio, float alto, Material m, Vector3? rot = null, bool solido = false)
        {
            var o = Primitivo(PrimitiveType.Cylinder, padre, nombre, pos, new Vector3(radio * 2f, alto / 2f, radio * 2f), m);
            o.transform.localPosition = pos;
            if (rot.HasValue) o.transform.localRotation = Quaternion.Euler(rot.Value);
            if (!solido) UnityEngine.Object.DestroyImmediate(o.GetComponent<Collider>());
            return o;
        }

        static GameObject Toro(Transform padre, string nombre, Vector3 pos, float radio, Material m)
        {
            // un aro hecho de pequeños cilindros (sin depender de modelos externos)
            var aro = new GameObject(nombre);
            aro.transform.SetParent(padre, false);
            aro.transform.localPosition = pos;
            int n = 24;
            for (int i = 0; i < n; i++)
            {
                float a = i / (float)n * 360f;
                var s = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                s.name = "Segmento";
                UnityEngine.Object.DestroyImmediate(s.GetComponent<Collider>());
                s.transform.SetParent(aro.transform, false);
                s.transform.localRotation = Quaternion.Euler(0f, 0f, a) * Quaternion.Euler(0f, 0f, 90f);
                s.transform.localPosition = Quaternion.Euler(0f, 0f, a) * Vector3.up * radio;
                s.transform.localScale = new Vector3(0.08f, radio * Mathf.PI / n * 1.05f, 0.08f);
                s.GetComponent<Renderer>().sharedMaterial = m;
            }
            return aro;
        }

        static void Suelo(Transform padre, string nombre, Vector3 pos, Vector2 tam, Material m, bool teletransporte)
        {
            var o = Primitivo(PrimitiveType.Cube, padre, nombre, pos, new Vector3(tam.x, 0.2f, tam.y), m);
            o.transform.localPosition = pos - Vector3.up * 0.1f;
            o.isStatic = true;
            if (teletransporte) Teletransporte(o);
        }

        static Light PuntoDeLuz(Transform padre, Vector3 pos, Color c, float intensidad, float alcance)
        {
            var l = new GameObject("Luz").AddComponent<Light>();
            l.transform.SetParent(padre, false);
            l.transform.localPosition = pos;
            l.type = LightType.Point;
            l.color = c;
            l.intensity = intensidad;
            l.range = alcance;
            l.shadows = LightShadows.None;
            return l;
        }

        static void Texto(Transform padre, string t, Vector3 pos, float tam, Color c, Quaternion? rot = null)
        {
            var o = new GameObject("Rótulo " + t);
            o.transform.SetParent(padre, false);
            o.transform.localPosition = pos;
            o.transform.localRotation = rot ?? Quaternion.Euler(0f, 180f, 0f);
            var tm = o.AddComponent<TextMesh>();
            tm.text = t;
            tm.anchor = TextAnchor.MiddleCenter;
            tm.alignment = TextAlignment.Center;
            tm.characterSize = tam * 0.1f;
            tm.fontSize = 100;
            tm.color = c;
            var fuente = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            if (fuente != null)
            {
                tm.font = fuente;
                o.GetComponent<MeshRenderer>().sharedMaterial = fuente.material;
            }
        }

        // ------------------------------------------------------------ materiales (se guardan como archivos .mat)
        static Material Mat(string nombre, Color color, float lisura, float metal = 0f, Color? emision = null, float intensidad = 1f)
        {
            string ruta = CarpetaMat + "/" + Limpio(nombre) + ".mat";
            var m = AssetDatabase.LoadAssetAtPath<Material>(ruta);
            if (m != null) return m;
            m = new Material(sombreador);
            if (m.HasProperty("_BaseColor")) m.SetColor("_BaseColor", color);
            if (m.HasProperty("_Color")) m.SetColor("_Color", color);
            if (m.HasProperty("_Smoothness")) m.SetFloat("_Smoothness", lisura);
            if (m.HasProperty("_Glossiness")) m.SetFloat("_Glossiness", lisura);
            if (m.HasProperty("_Metallic")) m.SetFloat("_Metallic", metal);
            if (emision.HasValue)
            {
                m.EnableKeyword("_EMISSION");
                m.SetColor("_EmissionColor", emision.Value * intensidad);
                m.globalIlluminationFlags = MaterialGlobalIlluminationFlags.RealtimeEmissive;
            }
            m.enableInstancing = true;
            AssetDatabase.CreateAsset(m, ruta);
            return m;
        }

        static string Limpio(string s)
        {
            foreach (char c in Path.GetInvalidFileNameChars()) s = s.Replace(c, '_');
            return s.Replace(' ', '_');
        }

        // ------------------------------------------------------------ XR Interaction Toolkit (sin depender de su versión)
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

        static void Teletransporte(GameObject o)
        {
            var t = TipoPorNombre("TeleportationArea");
            if (t != null && o.GetComponent(t) == null) o.AddComponent(t);
        }

        static void Cogible(GameObject o)
        {
            var rb = o.GetComponent<Rigidbody>() ?? o.AddComponent<Rigidbody>();
            rb.mass = 0.3f;
            rb.interpolation = RigidbodyInterpolation.Interpolate;
            var t = TipoPorNombre("XRGrabInteractable");
            if (t != null && o.GetComponent(t) == null) o.AddComponent(t);
        }
    }
}
