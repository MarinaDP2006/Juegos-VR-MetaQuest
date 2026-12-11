using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Calor del desierto (README, apartado 5): al sol sube; a la sombra de la roca o en un refugio baja.
    /// Se avisa en la muñeca, con un velo cálido y con vibración. Si llega al máximo, vuelves al último
    /// refugio con un fundido (penalización suave: la dificultad es fija y fácil).
    /// </summary>
    public class ExposicionCalor : MonoBehaviour
    {
        public static ExposicionCalor Instancia { get; private set; }

        public Light sol;
        [Tooltip("Segundos al sol hasta el máximo.")]
        public float segundosHastaMaximo = 240f;
        [Tooltip("Segundos a la sombra para enfriarse del todo.")]
        public float segundosParaEnfriar = 45f;
        public float avisoDesde = 0.7f;

        /// <summary>0..1</summary>
        public float Calor { get; private set; }
        public bool AlSol { get; private set; }
        public bool EnRefugio { get; private set; }

        float proximoAviso;

        void Awake() => Instancia = this;

        void Update()
        {
            var cabeza = JugadorVR.Instancia.Cabeza;
            Vector3 p = cabeza.position;
            EnRefugio = Refugio.En(p) != null;
            AlSol = !EnRefugio && sol != null && sol.enabled && sol.intensity > 0.2f && !Sombra(p);

            if (AlSol) Calor = Mathf.Min(1f, Calor + Time.deltaTime / segundosHastaMaximo);
            else Calor = Mathf.Max(0f, Calor - Time.deltaTime / segundosParaEnfriar);

            if (VelaPantalla.Instancia != null)
                VelaPantalla.Instancia.Tinte(PaletaDune.Especia, Mathf.InverseLerp(avisoDesde, 1f, Calor) * 0.28f);

            if (Calor >= avisoDesde && Time.time > proximoAviso)
            {
                proximoAviso = Time.time + Mathf.Lerp(6f, 2f, Mathf.InverseLerp(avisoDesde, 1f, Calor));
                EntradaVR.Vibrar(XRNode.LeftHand, 0.25f, 0.15f);
            }

            if (Calor >= 1f && VelaPantalla.Instancia != null && !VelaPantalla.Instancia.EnFundido)
                VolverAlRefugio();
        }

        bool Sombra(Vector3 p)
        {
            Vector3 haciaSol = -sol.transform.forward;
            // se empieza un poco fuera del cuerpo para no chocar con el propio jugador
            return Physics.Raycast(p + haciaSol * 0.6f, haciaSol, 400f, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore);
        }

        void VolverAlRefugio()
        {
            var j = JugadorVR.Instancia;
            Refugio mejor = null;
            float d = float.MaxValue;
            foreach (var r in Refugio.Todos)
            {
                float dr = (r.PuntoDeVuelta - j.Pies).sqrMagnitude;
                if (dr < d) { d = dr; mejor = r; }
            }
            if (mejor == null) return;
            GestorPartida.Instancia?.Avisar("Demasiado calor: vuelves a " + mejor.nombre);
            VelaPantalla.Instancia.FundidoCon(() =>
            {
                j.LlevarA(mejor.PuntoDeVuelta);
                Calor = 0.4f;
            }, 0.9f);
        }
    }
}
