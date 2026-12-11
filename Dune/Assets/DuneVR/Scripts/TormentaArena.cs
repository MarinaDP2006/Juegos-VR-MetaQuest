using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Tormenta de arena (README, apartado 5): un acontecimiento ambiental que afecta a la exploración.
    /// Cierra la visibilidad, sube el viento y llena el aire de arena alrededor del jugador.
    /// Dentro de un refugio o de una zona cubierta no te alcanza.
    /// </summary>
    public class TormentaArena : MonoBehaviour
    {
        public static TormentaArena Instancia { get; private set; }

        [Tooltip("Partículas de arena que siguen a la cabeza (las crea el constructor).")]
        public ParticleSystem arena;
        public Vector2 minutosEntreTormentas = new Vector2(6f, 10f);
        public float segundosDeTormenta = 90f;
        public float segundosDeTransicion = 12f;

        /// <summary>0..1 en el sitio donde está el jugador (0 si está a cubierto).</summary>
        public float IntensidadLocal { get; private set; }
        public float Intensidad { get; private set; }
        public bool Activa => Intensidad > 0.01f;
        public float SegundosHastaLaSiguiente => Mathf.Max(0f, proxima - Time.time);

        float proxima, inicio = -1f;

        void Awake() => Instancia = this;

        void Start() => Programar();

        void Programar() => proxima = Time.time + Random.Range(minutosEntreTormentas.x, minutosEntreTormentas.y) * 60f;

        /// <summary>Para misiones o pruebas: empieza una tormenta ya.</summary>
        public void Iniciar()
        {
            inicio = Time.time;
            GestorPartida.Instancia?.Avisar("Tormenta de arena: busca refugio");
        }

        void Update()
        {
            if (inicio < 0f && Time.time >= proxima) Iniciar();

            if (inicio >= 0f)
            {
                float t = Time.time - inicio;
                if (t < segundosDeTransicion) Intensidad = t / segundosDeTransicion;
                else if (t < segundosDeTormenta - segundosDeTransicion) Intensidad = 1f;
                else if (t < segundosDeTormenta) Intensidad = (segundosDeTormenta - t) / segundosDeTransicion;
                else { Intensidad = 0f; inicio = -1f; Programar(); }
            }

            var j = JugadorVR.Instancia;
            Vector3 p = j.Cabeza.position;
            var zona = ZonaDune.En(p);
            bool cubierto = Refugio.En(p) != null || (zona != null && zona.cubierta);
            IntensidadLocal = Mathf.MoveTowards(IntensidadLocal, cubierto ? Intensidad * 0.15f : Intensidad, Time.deltaTime * 0.5f);

            if (arena != null)
            {
                arena.transform.position = p;
                var e = arena.emission;
                e.rateOverTimeMultiplier = 400f * IntensidadLocal;
            }
        }
    }
}
