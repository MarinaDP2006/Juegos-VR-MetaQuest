using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Mide cuánto "llaman" tus pisadas a los gusanos (README, apartado 5).
    /// Cuenta la intensidad (quieto, caminar, correr) y el ritmo: un paso continuo y regular atrae mucho,
    /// mientras que avanzar a tramos cortos con pausas (el andar rítmico que enseñan los Fremen) apenas atrae.
    /// Sobre roca no hay ruido. Los números son de prototipo: se ajustan aquí, en el inspector.
    /// </summary>
    public class RuidoPisadas : MonoBehaviour
    {
        public static RuidoPisadas Instancia { get; private set; }

        [Header("Velocidades (m/s)")]
        public float umbralMovimiento = 0.25f;
        public float umbralCarrera = 3f;

        [Header("Ritmo")]
        [Tooltip("Segundos quieto que cuentan como pausa y rompen el ritmo.")]
        public float pausaQueRompeRitmo = 0.35f;
        [Tooltip("Segundos de paso continuo hasta que el ritmo es totalmente regular.")]
        public float segundosHastaRitmoRegular = 4f;

        [Header("Atracción por segundo")]
        public float atraccionBase = 0.008f;
        public float atraccionPorRitmo = 0.1f;
        public float multiplicadorCarrera = 2f;
        public float descansoEnArena = 0.04f;
        public float descansoEnRoca = 0.3f;

        /// <summary>0 = nada; 1 = un gusano viene a por ti.</summary>
        public float Atraccion { get; private set; }
        /// <summary>0 = pasos rotos e irregulares; 1 = ritmo constante.</summary>
        public float Regularidad { get; private set; }
        public bool SobreArena { get; private set; }
        public float Velocidad { get; private set; }
        /// <summary>Último punto sobre roca: donde vuelves si el desierto se complica.</summary>
        public Vector3 UltimoPuntoSeguro { get; private set; }

        Vector3 posAnterior;
        float tiempoContinuo, tiempoQuieto;
        Correr correr;

        void Awake() => Instancia = this;

        void Start()
        {
            correr = FindAnyObjectByType<Correr>();
            var j = JugadorVR.Instancia;
            posAnterior = j.Cabeza.position;
            UltimoPuntoSeguro = j.Pies;
        }

        void Update()
        {
            var j = JugadorVR.Instancia;
            float dt = Mathf.Max(Time.deltaTime, 0.0001f);
            Vector3 p = j.Cabeza.position;
            Vector3 d = p - posAnterior;
            d.y = 0f;
            posAnterior = p;
            // un salto grande en un frame no es una pisada: es un traslado (vuelta a un refugio, fundido...)
            if (d.magnitude > 1.5f) d = Vector3.zero;
            Velocidad = Mathf.Lerp(Velocidad, d.magnitude / dt, 1f - Mathf.Exp(-10f * dt));

            bool haySuelo = Superficie.Bajo(p, out Superficie.Tipo tipo, out Vector3 suelo);
            SobreArena = haySuelo && tipo == Superficie.Tipo.Arena && Refugio.En(p) == null;
            if (haySuelo && !SobreArena) UltimoPuntoSeguro = suelo;

            bool moviendo = Velocidad > umbralMovimiento;
            if (moviendo) { tiempoContinuo += dt; tiempoQuieto = 0f; }
            else
            {
                tiempoQuieto += dt;
                if (tiempoQuieto >= pausaQueRompeRitmo) tiempoContinuo = 0f;
            }
            Regularidad = Mathf.Clamp01(tiempoContinuo / segundosHastaRitmoRegular);

            if (!SobreArena)
            {
                Atraccion = Mathf.Max(0f, Atraccion - descansoEnRoca * dt);
                return;
            }
            if (!moviendo)
            {
                Atraccion = Mathf.Max(0f, Atraccion - descansoEnArena * dt);
                return;
            }
            bool corre = (correr != null && correr.Corriendo) || Velocidad > umbralCarrera;
            // el ritmo pesa al cuadrado: los tramos cortos casi no suman, el paso constante sí
            float ganancia = atraccionBase + atraccionPorRitmo * Regularidad * Regularidad;
            if (corre) ganancia *= multiplicadorCarrera;
            Atraccion = Mathf.Min(1f, Atraccion + ganancia * dt);
        }

        /// <summary>Lo llama el gusano cuando se va.</summary>
        public void Calmar() => Atraccion = 0f;
    }
}
