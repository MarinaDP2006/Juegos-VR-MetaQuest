using System.Collections.Generic;
using System.Linq;
using KitComun;
using TMPro;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace DuneVR.Herramientas
{
    /// <summary>
    /// Escena de creación de personaje (README, apartado 3): una sala excavada en la roca, el robot del jugador
    /// en una peana giratoria y dos paneles de botones que se tocan con la mano. Es la primera escena del build.
    /// </summary>
    public static partial class ConstructorDuneVR
    {
        static void ConstruirCreacion()
        {
            var escena = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            raiz = new GameObject("Creación de personaje").transform;
            terreno = null;

            // luz: cálida y baja, como el interior del sietch, pero suficiente para ver el robot
            var sol = new GameObject("Luz de la sala").AddComponent<Light>();
            sol.transform.SetParent(raiz, false);
            sol.type = LightType.Directional;
            sol.color = PaletaDune.LuzLampara;
            sol.intensity = 0.55f;
            sol.shadows = LightShadows.Soft;
            sol.transform.rotation = Quaternion.Euler(50f, 160f, 0f);
            RenderSettings.skybox = null;
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.Exponential;
            RenderSettings.fogColor = PaletaDune.NeblinaSietch;
            RenderSettings.fogDensity = 0.03f;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = PaletaDune.AmbienteSietch * 1.6f;

            Jugador(Vector3.zero);
            var g = Grupo("Sala");
            Roca(g, "Suelo", new Vector3(0f, -0.1f, 1f), new Vector3(10f, 0.2f, 10f), rocaSietch);
            Roca(g, "Techo", new Vector3(0f, 4.6f, 1f), new Vector3(10f, 0.4f, 10f), rocaSietch);
            Roca(g, "Pared fondo", new Vector3(0f, 2.2f, 5.2f), new Vector3(10f, 4.6f, 0.4f), rocaSietch);
            Roca(g, "Pared atrás", new Vector3(0f, 2.2f, -3.2f), new Vector3(10f, 4.6f, 0.4f), rocaSietch);
            Roca(g, "Pared O", new Vector3(-4.2f, 2.2f, 1f), new Vector3(0.4f, 4.6f, 10f), rocaSietch);
            Roca(g, "Pared E", new Vector3(4.2f, 2.2f, 1f), new Vector3(0.4f, 4.6f, 10f), rocaSietch);
            foreach (var p in new[] { new Vector3(-1.6f, 3.2f, 2.6f), new Vector3(1.6f, 3.2f, 2.6f) })
            {
                Cilindro(g, "Lámpara", p, 0.12f, 0.3f, lampara);
                PuntoDeLuz(g, p + Vector3.down * 0.3f, PaletaDune.LuzLampara, 2.2f, 7f);
            }

            // peana con el robot del jugador
            var peana = Grupo("Peana", g);
            peana.localPosition = new Vector3(0f, 0f, 2.1f);
            Cilindro(peana, "Disco", new Vector3(0f, 0.08f, 0f), 0.6f, 0.16f, metal, null, true);
            var robotT = Grupo("Robot del jugador", peana);
            robotT.localPosition = new Vector3(0f, 0.16f, 0f);
            robotT.localRotation = Quaternion.Euler(0f, 180f, 0f);
            var robot = robotT.gameObject.AddComponent<RobotHumanoide>();
            robot.medioCuerpo = true;
            robot.Reconstruir();
            robotT.gameObject.AddComponent<AnimadorRobot>().accion = AnimadorRobot.Accion.Saludar;

            var s = new GameObject("Sistemas");
            s.transform.SetParent(raiz, false);
            s.AddComponent<JugadorVR>();
            s.AddComponent<LocomocionDune>();
            var velo = AssetDatabase.LoadAssetAtPath<Material>(CarpetaMat + "/Velo.mat");
            if (velo != null) s.AddComponent<VelaPantalla>().plantillaVelo = velo;
            var cp = s.AddComponent<CreacionPersonaje>();
            cp.vistaPrevia = robot;
            cp.peana = peana;
            cp.escenaJuego = System.IO.Path.GetFileNameWithoutExtension(RutaEscena);

            var elegido = Mat("Botón elegido", PaletaDune.Especia, 0.4f, 0f, PaletaDune.Especia, 1.2f);
            string[][] opciones =
            {
                VestuarioJugador.Facciones, VestuarioJugador.Ocupaciones, VestuarioJugador.Siluetas, VestuarioJugador.Cuerpos,
                VestuarioJugador.Rostros, VestuarioJugador.Pelos, VestuarioJugador.ColoresPelo, VestuarioJugador.Edades,
            };
            var filas = new List<CreacionPersonaje.Fila>();
            for (int lado = 0; lado < 2; lado++)
            {
                var panel = Grupo(lado == 0 ? "Panel izquierdo" : "Panel derecho", g);
                panel.localPosition = new Vector3(lado == 0 ? -0.78f : 0.78f, 0f, 0.5f);
                panel.localRotation = Quaternion.Euler(0f, lado == 0 ? -52f : 52f, 0f);
                Bloque(panel, "Atril", new Vector3(0f, 0.6f, 0.06f), new Vector3(0.62f, 1.2f, 0.04f), roca, true);
                for (int k = 0; k < 4; k++)
                {
                    int f = lado * 4 + k;
                    float y = 1.52f - k * 0.2f;
                    Texto(panel, CreacionPersonaje.Nombres[f].ToUpperInvariant(), new Vector3(0f, y + 0.07f, 0f), 0.035f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);
                    var botones = new List<BotonVR>();
                    int n = opciones[f].Length;
                    for (int i = 0; i < n; i++)
                        botones.Add(Boton(panel, opciones[f][i], new Vector3((i - (n - 1) / 2f) * 0.145f, y, 0f), elegido, 0.13f));
                    filas.Add(new CreacionPersonaje.Fila { nombre = CreacionPersonaje.Nombres[f], botones = botones.ToArray() });
                }
            }
            cp.filas = filas.ToArray();

            var centro = Grupo("Panel central", g);
            centro.localPosition = new Vector3(0f, 0f, 0.62f);
            cp.empezar = Boton(centro, "EMPEZAR", new Vector3(0.2f, 0.95f, 0f), elegido, 0.24f);
            cp.continuar = Boton(centro, "CONTINUAR", new Vector3(-0.2f, 0.95f, 0f), elegido, 0.24f);
            cp.resumen = Texto(centro, "", new Vector3(0f, 2.35f, 1.45f), 0.09f, PaletaDune.TextoHUD, Quaternion.identity).GetComponent<TextMeshPro>();
            Texto(centro, "CREA TU PERSONAJE", new Vector3(0f, 2.75f, 1.5f), 0.16f, PaletaDune.TextoHUD, Quaternion.identity);
            Texto(centro, "Toca un botón con la mano", new Vector3(0f, 1.12f, 0f), 0.03f, PaletaDune.TextoSecundarioHUD, Quaternion.identity);

            EditorSceneManager.SaveScene(escena, RutaEscenaCreacion);
            var lista = EditorBuildSettings.scenes.Where(e => e.path != RutaEscena && e.path != RutaEscenaCreacion).ToList();
            lista.Insert(0, new EditorBuildSettingsScene(RutaEscena, true));
            lista.Insert(0, new EditorBuildSettingsScene(RutaEscenaCreacion, true));
            EditorBuildSettings.scenes = lista.ToArray();
        }

        static BotonVR Boton(Transform padre, string texto, Vector3 pos, Material elegido, float ancho)
        {
            var b = Grupo("Botón " + texto, padre);
            b.localPosition = pos;
            Bloque(b, "Marco", new Vector3(0f, 0f, 0.02f), new Vector3(ancho, 0.075f, 0.02f), metal, false);
            var tapa = Bloque(b, "Tapa", new Vector3(0f, 0f, 0f), new Vector3(ancho - 0.015f, 0.06f, 0.025f), rocaClara, false);
            Texto(b, texto, new Vector3(0f, 0f, -0.016f), ancho > 0.2f ? 0.03f : 0.019f, PaletaDune.JuntasRobot, Quaternion.identity);
            var bv = b.gameObject.AddComponent<BotonVR>();
            bv.tapa = tapa.transform;
            bv.marca = tapa.GetComponent<Renderer>();
            bv.normal = rocaClara;
            bv.elegido = elegido;
            bv.radio = 0.06f;
            return bv;
        }
    }
}
