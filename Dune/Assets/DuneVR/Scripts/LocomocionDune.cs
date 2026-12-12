using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Ajusta la locomoción del XR Origin (muestra Starter Assets del XR Interaction Toolkit) al README, apartado 6:
    /// andar con el joystick izquierdo (y correr, con Correr.cs), girar con el derecho y trepar por las paredes
    /// marcadas para escalar. El teletransporte no está en el diseño: queda apagado y se puede activar aquí.
    /// No hay menú de comodidad (README, apartado 11): esto se decide en el proyecto, no en el juego.
    /// Busca los componentes por nombre para no depender de la versión exacta del toolkit.
    /// </summary>
    [DefaultExecutionOrder(-80)]
    public class LocomocionDune : MonoBehaviour
    {
        [Tooltip("Teletransporte con el joystick derecho. Apagado por defecto: Dune se recorre andando.")]
        public bool teletransporte;
        [Tooltip("Giro suave en vez de giro por pasos de 45º.")]
        public bool giroSuave;
        [Tooltip("Mover el mundo agarrando el aire (Grab Move). No forma parte del diseño.")]
        public bool moverAgarrando;

        public string Resumen { get; private set; } = "";

        void Start()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            var raiz = j.Raiz;
            int tele = 0, giros = 0;
            foreach (var c in raiz.GetComponentsInChildren<Behaviour>(true))
            {
                if (c == null) continue;
                string n = c.GetType().Name;
                if (n.Contains("Teleport")) { c.enabled = teletransporte; tele++; }
                else if (n == "SnapTurnProvider") { c.enabled = !giroSuave; giros++; }
                else if (n == "ContinuousTurnProvider") { c.enabled = giroSuave; giros++; }
                else if (n.Contains("GrabMoveProvider") || n == "TwoHandedGrabMoveProvider") c.enabled = moverAgarrando;
            }
            // los objetos del teletransporte (rayo y retícula) también se esconden
            foreach (var t in raiz.GetComponentsInChildren<Transform>(true))
                if (t.name.Contains("Teleport Interactor") || t.name == "Teleportation") t.gameObject.SetActive(teletransporte);
            Resumen = "teletransporte " + (teletransporte ? "sí" : "no") + " (" + tele + " piezas), giro " + (giroSuave ? "suave" : "por pasos") + " (" + giros + " proveedores)";
        }

        /// <summary>Apaga la locomoción del rig (andar, girar, teletransporte, gravedad, trepar) al subir a un vehículo
        /// y guarda solo lo que estaba encendido, para no encender al bajar lo que estaba apagado (el teletransporte).</summary>
        public static void Apagar(Transform rig, System.Collections.Generic.List<Behaviour> apagados)
        {
            apagados.Clear();
            foreach (var b in rig.GetComponentsInChildren<Behaviour>(true))
            {
                if (b == null || !b.enabled) continue;
                for (var t = b.GetType(); t != null; t = t.BaseType)
                {
                    string n = t.Name;
                    if (n.Contains("ContinuousMove") || n.Contains("TurnProvider") || n.Contains("Teleportation") || n.Contains("Gravity") || n.Contains("Climb"))
                    {
                        b.enabled = false;
                        apagados.Add(b);
                        break;
                    }
                }
            }
        }

        public static void Encender(System.Collections.Generic.List<Behaviour> apagados)
        {
            foreach (var b in apagados) if (b != null) b.enabled = true;
            apagados.Clear();
        }

        /// <summary>La mano robot de un lado (para las poses al agarrar).</summary>
        public static KitComun.ManoRobot Mano(UnityEngine.XR.XRNode nodo)
        {
            foreach (var m in FindObjectsByType<KitComun.ManoRobot>()) if (m.mano == nodo) return m;
            return null;
        }
    }
}
