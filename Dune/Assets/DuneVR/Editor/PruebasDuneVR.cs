using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using UnityEditor;
using UnityEditor.PackageManager.UI;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Pruebas sin visor, para lanzar desde la línea de órdenes (modo batch) o desde el menú «Dune VR › Pruebas».
    ///
    ///   Unity.exe -batchmode -projectPath Dune -executeMethod DuneVR.Herramientas.PruebasDuneVR.ImportarMuestras -quit
    ///   Unity.exe -batchmode -projectPath Dune -executeMethod DuneVR.Herramientas.PruebasDuneVR.ConstruirTodo -quit
    ///   Unity.exe -batchmode -projectPath Dune -executeMethod DuneVR.Herramientas.PruebasDuneVR.ProbarEnPlay -salida C:/ruta/capturas
    ///
    /// ProbarEnPlay entra en Play, deja correr la escena unos segundos, comprueba que las manos robot y los NPC
    /// existen, mide cuánto anda cada NPC (y si patina) y guarda capturas de cámara en la carpeta de salida.
    /// Escribe el informe en la consola (Editor.log) y en «informe.txt». Sale con código 0 si todo va bien.
    /// </summary>
    public static class PruebasDuneVR
    {
        const string Paquete = "com.unity.xr.interaction.toolkit";

        // ------------------------------------------------------------ muestras del XR Interaction Toolkit
        /// <summary>Importa Starter Assets (XR Origin con andar, girar y teletransporte) y el simulador de visor.</summary>
        [MenuItem("Dune VR/Pruebas/Importar muestras de XRI")]
        public static void ImportarMuestras()
        {
            var info = UnityEditor.PackageManager.PackageInfo.FindForPackageName(Paquete);
            if (info == null) { Debug.LogError("Dune VR: falta el paquete " + Paquete); return; }
            foreach (var s in Sample.FindByPackage(Paquete, info.version))
            {
                if (s.displayName != "Starter Assets" && s.displayName != "XR Interaction Simulator" && s.displayName != "XR Device Simulator") continue;
                if (s.isImported) { Debug.Log("Dune VR: muestra ya importada: " + s.displayName); continue; }
                bool ok = s.Import(Sample.ImportOptions.HideImportWindow | Sample.ImportOptions.OverridePreviousImports);
                Debug.Log("Dune VR: muestra " + s.displayName + (ok ? " importada" : " NO importada"));
            }
            AssetDatabase.Refresh();
        }

        public static bool MuestrasImportadas =>
            AssetDatabase.FindAssets("XR Origin (XR Rig) t:Prefab").Length > 0;

        /// <summary>URP para Quest y construir todas las escenas, sin diálogos.</summary>
        [MenuItem("Dune VR/Pruebas/Configurar y construir todo")]
        public static void ConstruirTodo()
        {
            ConfiguradorURPQuest.Configurar();
            ConstructorDuneVR.Construir();
        }

        // ------------------------------------------------------------ prueba en Play
        static string salida;
        static double inicio;
        static int fase;
        static readonly Dictionary<string, Vector3> posiciones = new Dictionary<string, Vector3>();
        static readonly StringBuilder informe = new StringBuilder();
        static int fallos;
        static string escenaPrueba;

        [MenuItem("Dune VR/Pruebas/Probar el mapa en Play")]
        public static void ProbarEnPlay() => ProbarEscena(ConstructorDuneVR.RutaEscena);

        /// <summary>Vistas del mapa completo de Arrakis para las capturas (se añaden al reanudar tras la recarga).</summary>
        static void VistasDelMapa()
        {
            VistasExtra.Clear();
            var a = ConstructorDuneVR.CentroArrakeen;
            VistasExtra.Add(("arrakeen_aire", a + new Vector3(-60f, 160f, -420f), a));
            VistasExtra.Add(("residencia_patio", a + new Vector3(-110f, 1.7f, 16f), a + new Vector3(-110f, 6f, 70f)));
            VistasExtra.Add(("fortaleza", a + new Vector3(120f, 2f, -10f), a + new Vector3(138f, 30f, 92f)));
            VistasExtra.Add(("aterrizaje", a + new Vector3(-40f, 6f, -230f), a + new Vector3(0f, 2f, -170f)));
            VistasExtra.Add(("instalaciones", new Vector3(-450f, 25f, 600f), new Vector3(-440f, 8f, 790f)));
            VistasExtra.Add(("salida_canon", new Vector3(0f, 1.7f, 70f), new Vector3(0f, 3f, 300f)));
            VistasExtra.Add(("mapa_aire", new Vector3(0f, 420f, -300f), new Vector3(0f, 0f, 600f)));
            VistasExtra.Add(("canones_sur", new Vector3(-560f, 60f, -40f), new Vector3(-560f, 10f, 160f)));
            VistasExtra.Add(("orni_atreides", a + new Vector3(-36f, 4f, -162f), a + new Vector3(-26f, 2f, -150f)));
            VistasExtra.Add(("orni_harkonnen", new Vector3(-462f, 25f, 688f), new Vector3(-450f, 18f, 700f)));
            VistasExtra.Add(("gusano_montable", new Vector3(72f, 8f, 252f), new Vector3(60f, 2f, 258f)));
            VistasExtra.Add(("sietch_interior", new Vector3(0f, 2.4f, -6f), new Vector3(0f, 1.5f, -26f)));
            VistasExtra.Add(("cosechadora", new Vector3(-480f, 30f, 700f), new Vector3(-432f, 14f, 790f)));
            VistasExtra.Add(("nave_estrellada", new Vector3(185f, 22f, 540f), new Vector3(130f, 6f, 600f)));
            VistasExtra.Add(("explosion_especia", new Vector3(-90f, 40f, 760f), new Vector3(-90f, 30f, 930f)));
            VistasExtra.Add(("cuenca_hagga", new Vector3(-200f, 60f, 1000f), new Vector3(-60f, 0f, 1220f)));
        }

        [MenuItem("Dune VR/Pruebas/Probar la creación de personaje en Play")]
        public static void ProbarCreacion() => ProbarEscena(ConstructorDuneVR.RutaEscenaCreacion);

        static void ProbarEscena(string ruta)
        {
            var args = Environment.GetCommandLineArgs();
            int i = Array.IndexOf(args, "-salida");
            salida = i >= 0 && i + 1 < args.Length ? args[i + 1] : Path.Combine(Application.temporaryCachePath, "PruebasDuneVR");
            Directory.CreateDirectory(salida);
            escenaPrueba = ruta;
            EditorSceneManager.OpenScene(ruta, OpenSceneMode.Single);
            // entrar en Play recarga el dominio y borra lo estático: la prueba sigue tras la recarga con SessionState
            // la prueba crea una partida: la tuya se aparta y se devuelve al terminar
            if (File.Exists(RutaPartida)) File.Copy(RutaPartida, RutaPartida + ".antes_de_prueba", true);
            SessionState.SetString(ClavePrueba, ruta + "|" + salida);
            EditorApplication.EnterPlaymode();
        }

        const string ClavePrueba = "DuneVR.PruebaEnCurso";

        [InitializeOnLoadMethod]
        static void Reanudar()
        {
            string v = SessionState.GetString(ClavePrueba, "");
            if (string.IsNullOrEmpty(v)) return;
            var partes = v.Split('|');
            escenaPrueba = partes[0];
            salida = partes[1];
            informe.Clear();
            posiciones.Clear();
            fallos = 0;
            fase = 0;
            if (escenaPrueba == ConstructorDuneVR.RutaEscena) VistasDelMapa();
            EditorApplication.update += Paso;
        }

        static void Linea(string s)
        {
            informe.AppendLine(s);
            Debug.Log("[PruebaDune] " + s);
        }

        static void Fallo(string s)
        {
            fallos++;
            Linea("FALLO: " + s);
        }

        static void Paso()
        {
            if (!EditorApplication.isPlaying) return;
            if (fase == 0) { inicio = EditorApplication.timeSinceStartup; fase = 1; Linea("Escena: " + escenaPrueba); return; }
            double t = EditorApplication.timeSinceStartup - inicio;
            if (escenaPrueba == ConstructorDuneVR.RutaEscenaCreacion) { PasoCreacion(t); return; }

            if (fase == 1 && t > 3.0)
            {
                fase = 2;
                ComprobarManos();
                foreach (var r in UnityEngine.Object.FindObjectsByType<KitComun.RobotHumanoide>())
                    posiciones[Nombre(r)] = r.transform.position;
                Linea("NPC robot en escena: " + posiciones.Count);
                Capturas("a");
                ComprobarLocomocion();
            }
            else if (fase == 2 && t > 13.0)
            {
                fase = 3;
                MedirNpcs();
                MedirLocomocion();
                ExtraPrueba?.Invoke(informe);
                Capturas("b");
                Terminar();
            }
        }

        /// <summary>Otras partes (armas, creación de personaje) añaden aquí sus comprobaciones.</summary>
        public static event Action<StringBuilder> ExtraPrueba;

        static string Nombre(Component c) => c.gameObject.name + "#" + c.GetEntityId();

        static void ComprobarManos()
        {
            var manos = UnityEngine.Object.FindObjectsByType<KitComun.ManoRobot>();
            Linea("Manos robot: " + manos.Length);
            if (manos.Length != 2) Fallo("se esperaban 2 manos robot");
            var cam = Camera.main;
            if (cam == null) { Fallo("no hay cámara principal"); return; }
            foreach (var m in manos)
            {
                var rs = m.GetComponentsInChildren<Renderer>();
                var vp = cam.WorldToViewportPoint(m.transform.position);
                bool visible = rs.Length > 0 && rs[0].enabled && vp.z > 0f && vp.x > 0f && vp.x < 1f && vp.y > 0f && vp.y < 1f;
                Linea("  " + m.mano + ": " + rs.Length + " renderizadores, en el campo de visión: " + visible);
                if (rs.Length == 0 || !visible) Fallo("la mano " + m.mano + " no se ve");
            }
        }

        static void MedirNpcs()
        {
            int andan = 0;
            foreach (var r in UnityEngine.Object.FindObjectsByType<KitComun.RobotHumanoide>())
            {
                if (!posiciones.TryGetValue(Nombre(r), out var antes)) continue;
                var malla = r.GetComponentInChildren<SkinnedMeshRenderer>();
                if (!r.medioCuerpo || malla == null || malla.sharedMesh.bounds.min.y < 0.4f)
                    Fallo(r.gameObject.name + " no tiene una silueta de medio cuerpo");
                float d = Vector3.Distance(antes, r.transform.position);
                var rut = r.GetComponent<RutinaNPC>();
                string extra = "";
                var anim = r.GetComponent<KitComun.AnimadorRobot>();
                if (anim != null) extra = " · animador: " + anim.Estado;
                if (d > 0.5f) andan++;
                Linea("  " + r.gameObject.name + ": anduvo " + d.ToString("0.00") + " m" + (rut != null ? " · rutina: " + rut.AccionActual : "") + extra);
                if (anim != null && anim.Patinaje > 0.25f) Fallo(r.gameObject.name + " patina (" + anim.Patinaje.ToString("0.00") + ")");
            }
            Linea("NPC que se han movido: " + andan);
            if (posiciones.Count > 0 && escenaPrueba == ConstructorDuneVR.RutaEscena && andan == 0) Fallo("ningún NPC anda");
        }

        // ------------------------------------------------------------ locomoción (parte c)
        static Vector3 puntoCaida;

        static void ComprobarLocomocion()
        {
            var j = JugadorVR.Instancia;
            if (j == null || j.Raiz == null) { Fallo("no hay rig del jugador"); return; }
            var loco = UnityEngine.Object.FindFirstObjectByType<LocomocionDune>();
            Linea("Locomoción: " + (loco != null ? loco.Resumen : "sin LocomocionDune"));
            if (loco == null) Fallo("falta LocomocionDune");
            bool Activo(string nombre) => j.Raiz.GetComponentsInChildren<Behaviour>(true).Any(b => b.isActiveAndEnabled && DeTipo(b.GetType(), nombre));
            static bool DeTipo(Type t, string n) { for (; t != null; t = t.BaseType) if (t.Name == n) return true; return false; }
            bool andar = Activo("ContinuousMoveProvider"), girar = Activo("SnapTurnProvider") || Activo("ContinuousTurnProvider");
            bool tele = Activo("TeleportationProvider"), gravedad = Activo("GravityProvider");
            Linea("  andar: " + andar + " · girar: " + girar + " · teletransporte: " + tele + " · gravedad: " + gravedad);
            if (!andar) Fallo("no hay movimiento continuo con el joystick");
            if (!girar) Fallo("no hay giro");
            if (tele) Fallo("el teletransporte debería estar apagado por defecto");
            Linea("  correr: " + (UnityEngine.Object.FindFirstObjectByType<Correr>() != null));

            var nav = UnityEngine.Object.FindFirstObjectByType<NavMeshArrakis>();
            var tri = UnityEngine.AI.NavMesh.CalculateTriangulation();
            Linea("Navegación NPC: " + (nav != null ? nav.datos.Length : 0) + " zonas, " + tri.vertices.Length + " vértices");
            if (tri.vertices.Length == 0) Fallo("no hay malla de navegación");

            // gravedad: dejo al jugador a 2 m sobre una duna y miro si baja al suelo
            float x = 30f, z = 230f;
            puntoCaida = new Vector3(x, ConstructorDuneVR.AlturaMundo(x, z), z);
            j.Raiz.position = puntoCaida + Vector3.up * 2f;
            Physics.SyncTransforms();
        }

        static void MedirLocomocion()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            float suelo = Terrain.activeTerrain != null ? Terrain.activeTerrain.SampleHeight(j.Raiz.position) + Terrain.activeTerrain.transform.position.y : puntoCaida.y;
            float h = j.Raiz.position.y - suelo;
            Linea("Jugador sobre la duna: " + h.ToString("0.00") + " m del suelo (empezó a 2 m)");
            if (Mathf.Abs(h) > 0.5f) Fallo("la gravedad no deja al jugador en el suelo");
            int porMalla = UnityEngine.Object.FindObjectsByType<RutinaNPC>().Count(r => r.PorMalla);
            Linea("NPC que van por la malla de navegación: " + porMalla);

            // objetos sueltos: que se puedan agarrar y que no hayan atravesado el suelo
            var objetos = UnityEngine.Object.FindObjectsByType<ObjetoAgarrable>();
            int agarrables = objetos.Count(o => o.GetComponent<UnityEngine.XR.Interaction.Toolkit.Interactables.XRGrabInteractable>() != null);
            int caidos = 0;
            foreach (var o in objetos)
            {
                var p = o.transform.position;
                var ter = Terrain.activeTerrain;
                if (ter != null && p.y < ter.SampleHeight(p) + ter.transform.position.y - 0.5f) caidos++;
            }
            Linea("Objetos para coger: " + objetos.Length + " (con XRGrabInteractable: " + agarrables + ", sin suelo debajo: " + caidos + ")");
            if (objetos.Length == 0 || agarrables != objetos.Length) Fallo("faltan objetos agarrables");
            if (caidos > 0) Fallo(caidos + " objetos han atravesado el suelo");

            // vehículos: subir y bajar del ornitóptero (sin mandos no se puede volar en la prueba)
            var ornis = UnityEngine.Object.FindObjectsByType<VehiculoOrnitoptero>();
            var gusanos = UnityEngine.Object.FindObjectsByType<MonturaGusano>();
            Linea("Vehículos: " + ornis.Length + " ornitópteros (" + string.Join(", ", ornis.Select(o => o.faccion.ToString())) + "), " + gusanos.Length + " gusano montable");
            if (ornis.Length != 2 || gusanos.Length != 1) Fallo("faltan vehículos");
            var plano = BindingFlags.Instance | BindingFlags.NonPublic;
            foreach (var o in ornis)
            {
                j.LlevarA(o.asiento.position - o.transform.right * 1.5f);
                o.GetType().GetMethod("Update", plano).Invoke(o, null);   // coge el rig
                o.GetType().GetMethod("Subir", plano).Invoke(o, null);
                bool sentado = o.Pilotado && j.Raiz.parent == o.asiento && Mathf.Abs(j.Raiz.lossyScale.x - 1f) < 0.01f;
                bool andarApagado = !j.Raiz.GetComponentsInChildren<Behaviour>().Any(b => b.enabled && b.GetType().Name.Contains("MoveProvider"));
                o.GetType().GetMethod("Bajar", plano).Invoke(o, null);
                bool bajado = !o.Pilotado && j.Raiz.parent == null && j.Raiz.GetComponentsInChildren<Behaviour>().Any(b => b.enabled && b.GetType().Name.Contains("MoveProvider"));
                bool teleApagado = !j.Raiz.GetComponentsInChildren<Behaviour>().Any(b => b.enabled && b.GetType().Name == "TeleportationProvider");
                Linea("  " + o.name + ": subir " + sentado + " (andar apagado " + andarApagado + "), bajar " + bajado + ", teletransporte sigue apagado " + teleApagado);
                if (!sentado || !andarApagado || !bajado || !teleApagado) Fallo("subir o bajar del " + o.name + " no funciona");
            }
            foreach (var g in gusanos)
            {
                // ¿se alcanza un garfio desde la arena? mano a 1,2 m del suelo, al lado del gusano
                var garfio = g.garfios[1];
                Vector3 mano = g.transform.position + g.transform.right * 2.4f + Vector3.up * 1.2f;
                Vector3 a = garfio.position - garfio.up * 1.4f, b = garfio.position + garfio.up * 1.4f;
                float t = Mathf.Clamp01(Vector3.Dot(mano - a, b - a) / (b - a).sqrMagnitude);
                float d = Vector3.Distance(mano, a + (b - a) * t);
                Vector3 manoMontado = g.lomo.position + Vector3.up * 1.0f + g.transform.right * 0.35f;
                t = Mathf.Clamp01(Vector3.Dot(manoMontado - a, b - a) / (b - a).sqrMagnitude);
                float d2 = Vector3.Distance(manoMontado, a + (b - a) * t);
                Linea("  gusano: " + g.segmentos.Length + " segmentos; garfio a " + d.ToString("0.00") + " m de la mano desde la arena y a " + d2.ToString("0.00") + " m montado");
                if (d > 0.7f || d2 > 0.7f) Fallo("los garfios del gusano no se alcanzan");
            }

            ComprobarArmasYRealismo();
        }

        static void ComprobarArmasYRealismo()
        {
            var armasFuego = UnityEngine.Object.FindObjectsByType<ArmaDeFuego>();
            var escudos = UnityEngine.Object.FindObjectsByType<EscudoHoltzman>();
            var receptores = UnityEngine.Object.FindObjectsByType<RecibeGolpe>();
            var polvo = UnityEngine.Object.FindFirstObjectByType<PolvoDesierto>();
            bool tieneAgarre(Component c) => c.GetComponent<UnityEngine.XR.Interaction.Toolkit.Interactables.XRGrabInteractable>() != null;
            int fuegoAgarrables = armasFuego.Count(tieneAgarre);
            int escudosAgarrables = escudos.Count(tieneAgarre);
            Linea("Armas de fuego: " + armasFuego.Length + " (agarrables " + fuegoAgarrables + "), escudos: " + escudos.Length + " (agarrables " + escudosAgarrables + "), objetivos con RecibeGolpe: " + receptores.Length + ", polvo: " + (polvo != null));
            if (armasFuego.Length < 3 || fuegoAgarrables != armasFuego.Length) Fallo("faltan armas de fuego agarrables");
            if (escudos.Length < 3 || escudosAgarrables != escudos.Length) Fallo("faltan escudos Holtzman agarrables");
            if (receptores.Length < 3) Fallo("faltan muñecos o enemigos con RecibeGolpe");
            if (polvo == null) Fallo("falta PolvoDesierto");

            var sietch = GameObject.Find("Sietch Tabr");
            if (sietch != null)
            {
                var lucesConSombra = sietch.GetComponentsInChildren<Light>(true).Count(l => l.shadows != LightShadows.None);
                var textosRotos = sietch.GetComponentsInChildren<TMPro.TMP_Text>(true).Count(t => { var r = t.GetComponent<Renderer>(); return r != null && r.sharedMaterial != null && r.sharedMaterial.shader.name.Contains("Simple Lit"); });
                if (lucesConSombra > 0) Fallo("el sietch tiene " + lucesConSombra + " luces con sombra");
                if (textosRotos > 0) Fallo("el sietch tiene " + textosRotos + " textos con material de roca");
            }

            var muneco = UnityEngine.Object.FindFirstObjectByType<MunecoPractica>();
            if (muneco != null)
            {
                var rg = muneco.GetComponent<RecibeGolpe>();
                int antes = rg != null ? rg.Golpes : -1;
                rg?.Golpe(muneco.transform.position + Vector3.up * 1.3f, Vector3.forward, 6f, "Prueba");
                if (rg == null || rg.Golpes != antes + 1 || (muneco.marcador != null && !muneco.marcador.text.Contains((antes + 1).ToString())))
                    Fallo("el golpe al muñeco no actualizó RecibeGolpe o el marcador");
            }

            var soldado = receptores.FirstOrDefault(r => r.GetComponent<KitComun.RobotHumanoide>() != null);
            if (soldado != null)
            {
                int antes = soldado.Golpes;
                soldado.Golpe(soldado.transform.position + Vector3.up, Vector3.forward, 5f, "Prueba");
                if (soldado.Golpes != antes + 1) Fallo("el golpe al NPC enemigo no se registró");
            }

            if (escudos.Length > 0)
            {
                var e = escudos[0];
                var m = typeof(EscudoHoltzman);
                var flags = BindingFlags.Instance | BindingFlags.NonPublic;
                m.GetMethod("PonerEnCintura", flags)?.Invoke(e, null);
                m.GetMethod("LateUpdate", flags)?.Invoke(e, null);
                bool activado = (bool)(m.GetMethod("IntentarActivar", flags)?.Invoke(e, null) ?? false);
                bool escalaOk = Mathf.Abs(e.transform.lossyScale.x - 1f) < 0.01f && e.transform.parent == null;
                bool detieneRapido = e.Detiene(10f);
                bool dejaLento = !e.Detiene(1.5f);
                Linea("  escudo Holtzman: activado " + activado + ", escala sin heredar " + escalaOk + ", detiene rápido " + detieneRapido + ", pasa lento " + dejaLento);
                if (!activado || !escalaOk || !detieneRapido || !dejaLento)
                    Fallo("el escudo Holtzman no funciona según la regla de Dune");
                m.GetMethod("EstablecerActivo", flags)?.Invoke(e, new object[] { false });
            }
        }

        // ------------------------------------------------------------ prueba de la creación de personaje
        static int versionAntes, finCarga;

        static void PasoCreacion(double t)
        {
            var cp = UnityEngine.Object.FindFirstObjectByType<CreacionPersonaje>();
            if (fase == 1 && t > 3.0)
            {
                fase = 2;
                if (cp == null) { Fallo("no hay CreacionPersonaje"); Terminar(); return; }
                ComprobarManos();
                Linea("Filas de opciones: " + cp.filas.Length + ", botones: " + cp.filas.Sum(f => f.botones.Length));
                if (cp.filas.Length != 8) Fallo("se esperaban 8 filas de opciones");
                versionAntes = cp.vistaPrevia.Version;
                var cam = Camera.main;
                if (cam != null) Captura(cam, "creacion_fremen");
                // elige como lo haría la mano: pulsando los botones
                cp.filas[0].botones[1].Pulsar();   // Casa Atreides
                cp.filas[1].botones[2].Pulsar();   // Guerrero
                cp.filas[2].botones[1].Pulsar();   // silueta femenina
                cp.filas[3].botones[2].Pulsar();   // fuerte
                cp.filas[5].botones[2].Pulsar();   // pelo largo
                cp.filas[6].botones[2].Pulsar();   // rojizo
                cp.filas[7].botones[2].Pulsar();   // mayor
                Linea("Elegido: " + cp.resumen.text.Replace("\n", " | "));
                if (cp.vistaPrevia.Version == versionAntes) Fallo("la vista previa no se rehízo al elegir");
                if (cam != null) Captura(cam, "creacion_atreides");
                CapturaDesde("creacion_robot", cp.peana.position + new Vector3(0.6f, 1.4f, -1.6f), cp.peana.position + Vector3.up * 1f);
                cp.empezar.Pulsar();
            }
            else if (fase == 2 && t > 6.0 && (UnityEngine.SceneManagement.SceneManager.GetActiveScene().path == ConstructorDuneVR.RutaEscena && (finCarga += 1) > 60 || t > 60.0))
            {
                fase = 3;
                var activa = UnityEngine.SceneManagement.SceneManager.GetActiveScene();
                Linea("Escena tras Empezar: " + activa.name);
                if (activa.path != ConstructorDuneVR.RutaEscena) Fallo("Empezar no cargó Arrakis");
                var datos = GestorPartida.Almacen.Cargar();
                Linea("Partida guardada: facción " + datos.faccion + ", ocupación " + datos.ocupacion + ", creado " + datos.personaje.creado);
                if (datos.faccion != Faccion.CasaAtreides || !datos.personaje.creado) Fallo("la partida no guardó el personaje");
                var j = JugadorVR.Instancia;
                if (j != null)
                {
                    float d = Vector3.Distance(j.Pies, ConstructorDuneVR.CentroArrakeen + new Vector3(-110f, 0f, 28f));
                    Linea("Distancia del jugador a la llegada de la residencia Atreides: " + d.ToString("0.0") + " m");
                    if (d > 4f) Fallo("el jugador no empezó en la base Atreides");
                    var mano = UnityEngine.Object.FindFirstObjectByType<KitComun.ManoRobot>();
                    Linea("Manga de la mano: " + mano.manga + " (Atreides " + PaletaDune.UniformeAtreides + ")");
                    if (Camera.main != null) Captura(Camera.main, "inicio_atreides");
                }
                Terminar();
            }
        }

        static string RutaPartida => Path.Combine(Application.persistentDataPath, GestorPartida.Archivo);

        static void Terminar()
        {
            File.WriteAllText(Path.Combine(salida, "informe.txt"), informe.ToString());
            if (File.Exists(RutaPartida + ".antes_de_prueba")) { File.Copy(RutaPartida + ".antes_de_prueba", RutaPartida, true); File.Delete(RutaPartida + ".antes_de_prueba"); }
            Linea(fallos == 0 ? "PRUEBA OK" : "PRUEBA CON " + fallos + " FALLOS");
            EditorApplication.update -= Paso;
            SessionState.EraseString(ClavePrueba);
            if (Application.isBatchMode) { EditorApplication.Exit(fallos == 0 ? 0 : 1); return; }
            EditorApplication.ExitPlaymode();
        }

        // ------------------------------------------------------------ capturas
        public static readonly List<(string nombre, Vector3 pos, Vector3 mirar)> VistasExtra = new List<(string, Vector3, Vector3)>();

        static void Capturas(string sufijo)
        {
            var cam = Camera.main;
            if (cam != null) Captura(cam, "jugador_" + sufijo);
            var robots = UnityEngine.Object.FindObjectsByType<KitComun.RobotHumanoide>();
            foreach (var r in robots.Take(3))
            {
                Vector3 p = r.transform.position + r.transform.forward * 2.6f + Vector3.up * 1.5f;
                CapturaDesde("npc_" + Limpio(r.gameObject.name) + "_" + sufijo, p, r.transform.position + Vector3.up * 1.1f);
            }
            if (sufijo == "a")
                foreach (var v in VistasExtra) CapturaDesde("vista_" + v.nombre, v.pos, v.mirar);
        }

        /// <summary>Renderizadores dentro del frustum y no ocultos por su LOD: cota alta de las llamadas de dibujo antes del static batching.</summary>
        static string Visibles(Camera c)
        {
            var planos = GeometryUtility.CalculateFrustumPlanes(c);
            int n = 0, mats = 0;
            var distintos = new HashSet<Material>();
            foreach (var r in UnityEngine.Object.FindObjectsByType<Renderer>())
            {
                if (!r.enabled || !r.gameObject.activeInHierarchy || !GeometryUtility.TestPlanesAABB(planos, r.bounds)) continue;
                var lod = r.GetComponentInParent<LODGroup>();
                if (lod != null)
                {
                    float alto = lod.size * lod.transform.lossyScale.y / Mathf.Max(0.01f, Vector3.Distance(c.transform.position, lod.transform.TransformPoint(lod.localReferencePoint)));
                    float pantalla = alto / (2f * Mathf.Tan(c.fieldOfView * 0.5f * Mathf.Deg2Rad));
                    if (pantalla < lod.GetLODs()[0].screenRelativeTransitionHeight) continue;
                }
                n++;
                foreach (var m in r.sharedMaterials) if (m != null) { mats++; distintos.Add(m); }
            }
            return n + " renderizadores visibles, " + distintos.Count + " materiales distintos";
        }

        static string Estad(string n)
        {
            var p = typeof(UnityEditor.UnityStats).GetProperty(n, System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static);
            return p != null ? p.GetValue(null).ToString() : "?";
        }

        static string Limpio(string s) => new string(s.Where(char.IsLetterOrDigit).ToArray());

        public static void CapturaDesde(string nombre, Vector3 pos, Vector3 mirar)
        {
            var o = new GameObject("Cámara de prueba");
            var c = o.AddComponent<Camera>();
            o.transform.position = pos;
            o.transform.LookAt(mirar);
            c.fieldOfView = 70f;
            c.nearClipPlane = 0.05f;
            c.farClipPlane = Camera.main != null ? Camera.main.farClipPlane : 1500f;
            Captura(c, nombre);
            UnityEngine.Object.DestroyImmediate(o);
        }

        static void Captura(Camera c, string nombre)
        {
            const int w = 960, h = 540;
            var rt = new RenderTexture(w, h, 24, RenderTextureFormat.ARGB32) { antiAliasing = 4 };
            var antes = c.targetTexture;
            c.targetTexture = rt;
            c.Render();
            string stats = " (" + Visibles(c) + ")";
            c.targetTexture = antes;
            var prev = RenderTexture.active;
            RenderTexture.active = rt;
            var tex = new Texture2D(w, h, TextureFormat.RGB24, false);
            tex.ReadPixels(new Rect(0, 0, w, h), 0, 0);
            tex.Apply();
            RenderTexture.active = prev;
            File.WriteAllBytes(Path.Combine(salida, nombre + ".png"), tex.EncodeToPNG());
            UnityEngine.Object.DestroyImmediate(tex);
            rt.Release();
            UnityEngine.Object.DestroyImmediate(rt);
            Linea("Captura: " + nombre + ".png" + stats);
        }
    }
}
