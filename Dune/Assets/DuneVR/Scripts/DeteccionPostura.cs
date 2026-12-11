using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Detecta si juegas sentado o de pie (README, apartado 11) y ajusta la altura de la vista:
    /// sentado, sube la cámara hasta una altura de pie; de pie, usa la altura real del visor.
    /// Se recalcula al arrancar y al pulsar a la vez los dos joysticks.
    /// </summary>
    public class DeteccionPostura : MonoBehaviour
    {
        public float alturaDePie = 1.65f;
        [Tooltip("Por debajo de esta altura real de la cabeza se considera que estás sentado.")]
        public float umbralSentado = 1.25f;
        public float segundosAntesDeMedir = 1.5f;

        public bool Sentado { get; private set; }

        Transform desfase;   // el "Camera Offset" del XR Origin
        float medirEn;

        void Start()
        {
            var cabeza = JugadorVR.Instancia.Cabeza;
            desfase = cabeza.parent;
            medirEn = Time.time + segundosAntesDeMedir;
        }

        void Update()
        {
            if (desfase == null) return;
            bool ambos = EntradaVR.Mantenido(XRNode.LeftHand, EntradaVR.Boton.ClicJoystick)
                      && EntradaVR.Mantenido(XRNode.RightHand, EntradaVR.Boton.ClicJoystick);
            if (ambos && medirEn < 0f) medirEn = Time.time + 0.3f;
            if (medirEn >= 0f && Time.time >= medirEn)
            {
                medirEn = -1f;
                Medir();
            }
        }

        void Medir()
        {
            if (!InputDevices.GetDeviceAtXRNode(XRNode.Head).isValid) return;   // sin visor no hay nada que medir
            // altura real: la cabeza dentro del espacio de seguimiento, sin el ajuste que ya hubiéramos puesto
            float real = JugadorVR.Instancia.Cabeza.localPosition.y;
            Sentado = real < umbralSentado;
            var p = desfase.localPosition;
            p.y = Sentado ? alturaDePie - real : 0f;
            desfase.localPosition = p;
            GestorPartida.Instancia?.Avisar(Sentado ? "Modo sentado" : "Modo de pie");
        }
    }
}
