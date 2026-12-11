using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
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

        public static void ProbarEnPlay() => ProbarEscena(ConstructorDuneVR.RutaEscena);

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

            if (fase == 1 && t > 3.0)
            {
                fase = 2;
                ComprobarManos();
                foreach (var r in UnityEngine.Object.FindObjectsByType<KitComun.RobotHumanoide>())
                    posiciones[Nombre(r)] = r.transform.position;
                Linea("NPC robot en escena: " + posiciones.Count);
                Capturas("a");
            }
            else if (fase == 2 && t > 13.0)
            {
                fase = 3;
                MedirNpcs();
                ExtraPrueba?.Invoke(informe);
                Capturas("b");
                File.WriteAllText(Path.Combine(salida, "informe.txt"), informe.ToString());
                Linea(fallos == 0 ? "PRUEBA OK" : "PRUEBA CON " + fallos + " FALLOS");
                EditorApplication.update -= Paso;
                SessionState.EraseString(ClavePrueba);
                if (Application.isBatchMode) { EditorApplication.Exit(fallos == 0 ? 0 : 1); return; }
                EditorApplication.ExitPlaymode();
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
            Linea("Captura: " + nombre + ".png");
        }
    }
}
