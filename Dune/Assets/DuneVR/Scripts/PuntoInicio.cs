using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Dónde empieza el jugador: en la base de su facción (README, apartado 1: una base propia por facción).
    /// Fremen: Sietch Tabr. Casa Atreides: la residencia de Arrakeen. Casa Harkonnen: la fortaleza de Arrakeen.
    /// </summary>
    public class PuntoInicio : MonoBehaviour
    {
        public Transform fremen, atreides, harkonnen;

        public static PuntoInicio Instancia { get; private set; }

        void Awake() => Instancia = this;

        void Start()
        {
            var p = GestorPartida.Instancia;
            if (p == null || JugadorVR.Instancia == null) return;
            var t = Base(p.Datos.faccion);
            if (t != null) JugadorVR.Instancia.LlevarA(t.position, t.position + t.forward);
        }

        public Transform Base(Faccion f) => f == Faccion.CasaAtreides ? atreides : f == Faccion.CasaHarkonnen ? harkonnen : fremen;
    }
}
