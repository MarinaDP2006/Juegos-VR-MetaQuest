using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// NPC que acompaña al jugador en algunas misiones (README, apartado 4): mantiene cierta distancia,
    /// se mueve con comportamientos predeterminados y no conversa durante el acompañamiento.
    /// En la arena imita el paso a tramos para no llamar a los gusanos.
    /// </summary>
    [RequireComponent(typeof(RutinaNPC))]
    public class AcompananteNPC : MonoBehaviour
    {
        public bool acompanando = true;
        public float distanciaMinima = 3f;
        public float distanciaMaxima = 6f;
        public float velocidad = 1.6f;
        [Tooltip("Si se queda muy atrás (por un teletransporte), aparece cerca.")]
        public float distanciaParaReunirse = 30f;

        RutinaNPC rutina;
        float pausa;

        void Awake() => rutina = GetComponent<RutinaNPC>();

        void Update()
        {
            rutina.enabled = !acompanando;
            if (!acompanando) return;
            var j = JugadorVR.Instancia;
            if (j == null) return;

            Vector3 objetivo = j.Pies;
            Vector3 d = objetivo - transform.position;
            d.y = 0f;
            float dist = d.magnitude;

            if (dist > distanciaParaReunirse)
            {
                Vector3 detras = objetivo - Vector3.ProjectOnPlane(j.Cabeza.forward, Vector3.up).normalized * distanciaMinima;
                transform.position = AlSuelo(detras);
                return;
            }

            if (dist > 0.01f)
                transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(d), 1f - Mathf.Exp(-4f * Time.deltaTime));

            if (dist <= distanciaMaxima && dist >= distanciaMinima) return;

            bool enArena = Superficie.Bajo(transform.position + Vector3.up * 1.5f, out Superficie.Tipo t, out _) && t == Superficie.Tipo.Arena;
            if (enArena)
            {
                // paso a tramos: 1 s andando, 0,6 s quieto
                pausa += Time.deltaTime;
                if (pausa % 1.6f > 1f) return;
            }

            float sentido = dist > distanciaMaxima ? 1f : -1f;
            Vector3 siguiente = transform.position + d.normalized * sentido * velocidad * Time.deltaTime;
            transform.position = AlSuelo(siguiente);
        }

        static Vector3 AlSuelo(Vector3 p)
        {
            return Physics.Raycast(p + Vector3.up * 3f, Vector3.down, out RaycastHit hit, 10f, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore)
                ? hit.point
                : p;
        }
    }
}
