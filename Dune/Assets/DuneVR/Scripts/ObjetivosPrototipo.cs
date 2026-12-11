using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Objetivos DE PRUEBA para comprobar el guardado automático y el recorrido del prototipo.
    /// No son misiones de campaña: el contenido de las campañas está pendiente de diseño (README, apartado 2).
    /// </summary>
    public class ObjetivosPrototipo : MonoBehaviour
    {
        [System.Serializable]
        public class Objetivo
        {
            public string id;
            public string texto;
            [Tooltip("Se cumple al entrar en esta zona (si se indica).")]
            public ZonaDune zona;
            [Tooltip("Se cumple al llegar a esta cantidad de especia (si es > 0).")]
            public int especia;
        }

        public Objetivo[] objetivos = new Objetivo[0];

        public string TextoActual { get; private set; } = "";

        void Update()
        {
            var g = GestorPartida.Instancia;
            var j = JugadorVR.Instancia;
            if (g == null || j == null) return;

            foreach (var o in objetivos)
            {
                if (g.ObjetivoCompletado(o.id)) continue;
                TextoActual = o.texto;
                bool hecho = (o.zona == null || o.zona.Contiene(j.Cabeza.position))
                          && (o.especia <= 0 || g.Datos.especia >= o.especia);
                if (hecho) g.CompletarObjetivo(o.id);
                return;   // de uno en uno, en orden
            }
            TextoActual = "Prototipo completado";
        }
    }
}
