using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · Anima un <see cref="RobotHumanoide"/> por código, sin Animator ni clips: andar, reposo, trabajar,
    /// entrenar, conversar y saludar, con mezclas suaves entre ellas.
    ///
    /// Andar se detecta solo: si el objeto se desplaza (lo mueva una rutina, un acompañante o la física),
    /// las piernas dan pasos al ritmo de la velocidad real, así que el robot no patina.
    /// El juego solo elige la <see cref="accion"/> y, si quiere, a quién mira (<see cref="mirarA"/>).
    /// </summary>
    [RequireComponent(typeof(RobotHumanoide))]
    public class AnimadorRobot : MonoBehaviour
    {
        public enum Accion { Reposo, Trabajar, Entrenar, Conversar, Saludar }

        public Accion accion = Accion.Reposo;
        [Tooltip("Si se asigna, el robot gira la cabeza hacia aquí (el jugador cuando le habla).")]
        public Transform mirarA;
        [Tooltip("Metros que avanza en un ciclo completo de dos pasos, para un robot de 1,75 m.")]
        public float zancada = 1.35f;

        RobotHumanoide robot;
        int version = -1;
        readonly Transform[] h = new Transform[19];
        readonly Quaternion[] reposo = new Quaternion[19];
        readonly Vector3[] e = new Vector3[19];
        Vector3 caderaReposo;
        readonly float[] pesos = new float[5];
        float fase, pesoAndar, semilla;
        Vector3 ultimaPos;
        Vector2 cabezaActual;
        float amplitud = 1f;

        /// <summary>Velocidad sobre el suelo medida en el último fotograma (m/s).</summary>
        public float Velocidad { get; private set; }
        /// <summary>0-1: fracción reciente del tiempo en que se desplaza sin dar pasos (debería ser casi 0).</summary>
        public float Patinaje { get; private set; }
        /// <summary>Resumen legible para pruebas y depuración.</summary>
        public string Estado => (pesoAndar > 0.5f ? "andando " + Velocidad.ToString("0.0") + " m/s" : accion.ToString())
                                + (mirarA != null ? ", mirando a " + mirarA.name : "");

        void Awake()
        {
            robot = GetComponent<RobotHumanoide>();
            semilla = Random.value * 100f;
            ultimaPos = transform.position;
        }

        void LeerHuesos()
        {
            version = robot.Version;
            for (int i = 0; i < h.Length; i++)
            {
                h[i] = robot.Hueso((Vestuario.Hueso)i);
                reposo[i] = h[i] != null ? h[i].localRotation : Quaternion.identity;
            }
            var cadera = h[(int)Vestuario.Hueso.Cadera];
            caderaReposo = cadera != null ? cadera.localPosition : Vector3.zero;
        }

        void LateUpdate()
        {
            if (!robot.Construido) return;
            if (version != robot.Version) LeerHuesos();
            float dt = Time.deltaTime;
            if (dt <= 0f) return;
            float t = Time.time + semilla;

            // velocidad real sobre el suelo
            Vector3 mov = transform.position - ultimaPos;
            mov.y = 0f;
            ultimaPos = transform.position;
            if (mov.magnitude > 1f) mov = Vector3.zero;   // teletransporte (el acompañante se reúne con el jugador): no es un paso
            float velocidad = mov.magnitude / dt;
            Velocidad = Mathf.Lerp(Velocidad, velocidad, 1f - Mathf.Exp(-10f * dt));
            pesoAndar = Mathf.MoveTowards(pesoAndar, velocidad > 0.12f ? 1f : 0f, dt * 4f);
            Patinaje = Mathf.Lerp(Patinaje, Velocidad > 0.3f && pesoAndar < 0.5f ? 1f : 0f, 1f - Mathf.Exp(-1.5f * dt));
            // al correr la zancada se alarga y las piernas se abren más: los pies siguen sin resbalar
            float rapido = Mathf.Clamp01((Velocidad - 1.6f) / 2.4f);
            amplitud = Mathf.Lerp(amplitud, 1f + 0.45f * rapido, 1f - Mathf.Exp(-6f * dt));
            fase += mov.magnitude / (zancada * amplitud * Mathf.Max(0.3f, robot.Escala)) * Mathf.PI * 2f;
            if (pesoAndar <= 0f) fase = Mathf.MoveTowardsAngle(fase * Mathf.Rad2Deg, 0f, dt * 180f) * Mathf.Deg2Rad;

            for (int i = 0; i < pesos.Length; i++)
                pesos[i] = Mathf.MoveTowards(pesos[i], (int)accion == i ? 1f : 0f, dt * 3f);

            for (int i = 0; i < e.Length; i++) e[i] = Vector3.zero;

            Reposo(t, 1f);
            float quieto = 1f - pesoAndar;
            Andar(pesoAndar);
            if (pesos[1] > 0f) Trabajar(t, pesos[1] * quieto);
            if (pesos[2] > 0f) Entrenar(t, pesos[2] * quieto);
            if (pesos[3] > 0f) Conversar(t, pesos[3]);
            if (pesos[4] > 0f) Saludar(t, pesos[4]);
            Mirar(dt);

            for (int i = 0; i < h.Length; i++)
                if (h[i] != null) h[i].localRotation = reposo[i] * Quaternion.Euler(e[i]);

            var cadera = h[(int)Vestuario.Hueso.Cadera];
            if (cadera != null)
                cadera.localPosition = caderaReposo + Vector3.up * (0.016f * Mathf.Cos(fase * 2f) * pesoAndar * robot.Escala
                                                                    - 0.05f * pesos[2] * quieto * robot.Escala);
        }

        void Sumar(Vestuario.Hueso hueso, float x, float y, float z, float peso) => e[(int)hueso] += new Vector3(x, y, z) * peso;

        void Reposo(float t, float p)
        {
            Sumar(Vestuario.Hueso.Pecho, 1.6f * Mathf.Sin(t * 1.5f), 0f, 0f, p);   // "respira": un robot que parece vivo
            Sumar(Vestuario.Hueso.BrazoI, 0f, 0f, -3f, p);
            Sumar(Vestuario.Hueso.BrazoD, 0f, 0f, 3f, p);
            Sumar(Vestuario.Hueso.AntebrazoI, -4f - 2f * Mathf.Sin(t * 1.5f), 0f, 0f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, -4f - 2f * Mathf.Sin(t * 1.5f + 0.4f), 0f, 0f, p);
        }

        void Andar(float p)
        {
            if (p <= 0f) return;
            float s = Mathf.Sin(fase), c = Mathf.Cos(fase);
            p *= amplitud;
            // ángulos en X: negativo lleva el miembro hacia delante, positivo hacia atrás (rodilla y codo se doblan así)
            Sumar(Vestuario.Hueso.MusloI, -26f * s, 0f, 0f, p);
            Sumar(Vestuario.Hueso.MusloD, 26f * s, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PiernaI, 6f + 48f * Mathf.Max(0f, c), 0f, 0f, p);
            Sumar(Vestuario.Hueso.PiernaD, 6f + 48f * Mathf.Max(0f, -c), 0f, 0f, p);
            Sumar(Vestuario.Hueso.PieI, -10f * Mathf.Max(0f, c) + 8f * s, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PieD, -10f * Mathf.Max(0f, -c) - 8f * s, 0f, 0f, p);
            Sumar(Vestuario.Hueso.BrazoI, 20f * s, 0f, -4f, p);
            Sumar(Vestuario.Hueso.BrazoD, -20f * s, 0f, 4f, p);
            Sumar(Vestuario.Hueso.AntebrazoI, -14f - 10f * Mathf.Max(0f, -s), 0f, 0f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, -14f - 10f * Mathf.Max(0f, s), 0f, 0f, p);
            Sumar(Vestuario.Hueso.Cadera, 0f, 6f * s, 0f, p);
            Sumar(Vestuario.Hueso.Pecho, 3f, -9f * s, 0f, p);
            Sumar(Vestuario.Hueso.Cabeza, 0f, 3f * s, 0f, p);
        }

        void Trabajar(float t, float p)
        {
            float golpe = Mathf.Sin(t * 2.4f);
            Sumar(Vestuario.Hueso.Columna, 18f + 3f * golpe, 0f, 0f, p);
            Sumar(Vestuario.Hueso.Cabeza, 14f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.BrazoI, -45f + 8f * golpe, 0f, -6f, p);
            Sumar(Vestuario.Hueso.AntebrazoI, -50f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.BrazoD, -55f - 18f * golpe, 0f, 6f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, -45f + 20f * golpe, 0f, 0f, p);
            Sumar(Vestuario.Hueso.MusloI, -6f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PiernaI, 10f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.MusloD, 4f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PiernaD, 6f, 0f, 0f, p);
        }

        void Entrenar(float t, float p)
        {
            // kata de cuchillo: guardia baja, tajos diagonales y paso atrás
            float k = Mathf.Sin(t * 3.6f), k2 = Mathf.Sin(t * 1.8f);
            Sumar(Vestuario.Hueso.MusloI, -22f, 0f, -6f, p);
            Sumar(Vestuario.Hueso.PiernaI, 28f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PieI, -6f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.MusloD, 18f, 0f, 6f, p);
            Sumar(Vestuario.Hueso.PiernaD, 26f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.PieD, -12f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.Columna, 10f, 14f * k2, 0f, p);
            Sumar(Vestuario.Hueso.Pecho, 0f, 18f * k, 0f, p);
            Sumar(Vestuario.Hueso.BrazoD, -70f + 45f * k, 20f * k, 18f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, -35f - 25f * k, 0f, 0f, p);
            Sumar(Vestuario.Hueso.BrazoI, -50f, 0f, -12f, p);
            Sumar(Vestuario.Hueso.AntebrazoI, -75f, 0f, 0f, p);
            Sumar(Vestuario.Hueso.Cabeza, -6f, -10f * k, 0f, p);
        }

        void Conversar(float t, float p)
        {
            Sumar(Vestuario.Hueso.BrazoD, -22f + 10f * Mathf.Sin(t * 1.7f), 0f, 8f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, -55f + 15f * Mathf.Sin(t * 2.3f), 15f * Mathf.Sin(t * 1.1f), 0f, p);
            Sumar(Vestuario.Hueso.BrazoI, -8f + 6f * Mathf.Sin(t * 1.3f + 1f), 0f, -5f, p);
            Sumar(Vestuario.Hueso.Cabeza, 4f * Mathf.Sin(t * 1.4f), 8f * Mathf.Sin(t * 0.6f), 3f * Mathf.Sin(t * 0.9f), p);
            Sumar(Vestuario.Hueso.Pecho, 0f, 5f * Mathf.Sin(t * 0.7f), 0f, p);
        }

        void Saludar(float t, float p)
        {
            Sumar(Vestuario.Hueso.BrazoD, -20f, 0f, 150f, p);
            Sumar(Vestuario.Hueso.AntebrazoD, 0f, 0f, 25f * Mathf.Sin(t * 7f), p);
            Sumar(Vestuario.Hueso.Cabeza, -4f, 0f, 4f, p);
        }

        void Mirar(float dt)
        {
            var cabeza = h[(int)Vestuario.Hueso.Cabeza];
            Vector2 objetivo = new Vector2(0f, 12f * Mathf.Sin((Time.time + semilla) * 0.21f));   // mira alrededor, despacio
            if (mirarA != null && cabeza != null)
            {
                Vector3 d = transform.InverseTransformDirection(mirarA.position - cabeza.position);
                float yaw = Mathf.Atan2(d.x, d.z) * Mathf.Rad2Deg;
                float pitch = -Mathf.Atan2(d.y, new Vector2(d.x, d.z).magnitude) * Mathf.Rad2Deg;
                objetivo = new Vector2(Mathf.Clamp(pitch, -30f, 30f), Mathf.Clamp(yaw, -70f, 70f));
            }
            cabezaActual = Vector2.Lerp(cabezaActual, objetivo, 1f - Mathf.Exp(-5f * dt));
            Sumar(Vestuario.Hueso.Cabeza, cabezaActual.x * 0.7f, cabezaActual.y * 0.7f, 0f, 1f);
            Sumar(Vestuario.Hueso.Cuello, cabezaActual.x * 0.3f, cabezaActual.y * 0.3f, 0f, 1f);
        }
    }
}
