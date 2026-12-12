using System;
using UnityEngine;
using UnityEngine.AI;

namespace DuneVR
{
    /// <summary>
    /// Rutina programada de un NPC (README, apartado 4): caminar, trabajar, entrenar y conversar,
    /// en una lista de pasos que se repite. Es una máquina de estados sencilla, sin IA generativa.
    /// Mientras habla con el jugador, la rutina se pausa y el NPC le mira.
    /// </summary>
    public class RutinaNPC : MonoBehaviour
    {
        public enum Accion { Caminar, Trabajar, Entrenar, Conversar, Esperar }

        [Serializable]
        public class Paso
        {
            public Accion accion = Accion.Caminar;
            [Tooltip("Caminar: destino. Trabajar/Entrenar: sitio. Conversar: con quién (otro NPC).")]
            public Transform objetivo;
            public float segundos = 6f;
        }

        public Paso[] pasos = new Paso[0];
        public float velocidad = 1.1f;
        [Tooltip("Pieza que se anima (torso). Los brazos, si los hay, se llaman 'Brazo I' y 'Brazo D'.")]
        public Transform torso;

        public Accion AccionActual => pasos.Length > 0 ? pasos[indice].accion : Accion.Esperar;
        public bool Pausada { get; set; }
        public Transform MirarA { get; set; }

        int indice;
        float tiempo;
        Transform brazoI, brazoD;
        Quaternion torsoBase = Quaternion.identity;

        KitComun.AnimadorRobot animador;

        void Start()
        {
            animador = GetComponent<KitComun.AnimadorRobot>();
            if (torso != null)
            {
                torsoBase = torso.localRotation;
                brazoI = torso.Find("Brazo I");
                brazoD = torso.Find("Brazo D");
            }
        }

        void Update()
        {
            if (Pausada)
            {
                if (MirarA != null) Girar(MirarA.position, 4f);
                Animar(Accion.Esperar);
                return;
            }
            if (pasos.Length == 0) return;

            var paso = pasos[indice];
            tiempo += Time.deltaTime;
            bool terminado = false;

            switch (paso.accion)
            {
                case Accion.Caminar:
                    terminado = paso.objetivo == null || Andar(paso.objetivo.position);
                    break;
                case Accion.Trabajar:
                case Accion.Entrenar:
                    if (paso.objetivo == null || Andar(paso.objetivo.position))
                    {
                        if (paso.objetivo != null) Girar(paso.objetivo.position + paso.objetivo.forward, 3f);
                        terminado = tiempo >= paso.segundos;
                    }
                    else tiempo = 0f;
                    break;
                case Accion.Conversar:
                    if (paso.objetivo != null) Girar(paso.objetivo.position, 3f);
                    terminado = tiempo >= paso.segundos;
                    break;
                case Accion.Esperar:
                    terminado = tiempo >= paso.segundos;
                    break;
            }

            Animar(paso.accion);
            if (terminado)
            {
                indice = (indice + 1) % pasos.Length;
                tiempo = 0f;
            }
        }

        /// <summary>Devuelve true al llegar. Va por la malla de navegación si la hay (rodea muros y muebles)
        /// y pisa el suelo: dunas, rampas y escalones. Sin malla, va en línea recta.</summary>
        bool Andar(Vector3 destino)
        {
            Vector3 plano = destino - transform.position;
            plano.y = 0f;
            if (plano.magnitude < 0.15f) { ruta = null; return true; }

            if (ruta == null || (destinoRuta - destino).sqrMagnitude > 0.25f || Time.time > recalcular)
            {
                destinoRuta = destino;
                camino ??= new NavMeshPath();
                recalcular = Time.time + 3f;
                ruta = null;
                if (NavMesh.SamplePosition(transform.position, out var a, 2f, NavMesh.AllAreas) &&
                    NavMesh.SamplePosition(destino, out var b, 2f, NavMesh.AllAreas) &&
                    NavMesh.CalculatePath(a.position, b.position, NavMesh.AllAreas, camino) &&
                    camino.status == NavMeshPathStatus.PathComplete && camino.corners.Length > 1)
                {
                    ruta = camino.corners;
                    esquina = 1;
                }
                PorMalla = ruta != null;
            }

            Vector3 siguiente = destino;
            if (ruta != null)
            {
                while (esquina < ruta.Length - 1 && Plano(ruta[esquina] - transform.position).magnitude < 0.3f) esquina++;
                siguiente = esquina < ruta.Length - 1 ? ruta[esquina] : destino;
            }
            Vector3 d = Plano(siguiente - transform.position);
            if (d.sqrMagnitude < 0.0001f) return false;
            Girar(transform.position + d, 5f);
            Vector3 nueva = transform.position + d.normalized * Mathf.Min(velocidad * Time.deltaTime, d.magnitude);
            nueva.y = AlturaSuelo(nueva, transform.position.y);
            transform.position = nueva;
            caminando = true;
            return false;
        }

        static Vector3 Plano(Vector3 v) { v.y = 0f; return v; }

        /// <summary>Altura del suelo bajo el punto: la malla de navegación o, si no, un rayo hacia abajo.</summary>
        float AlturaSuelo(Vector3 p, float actual)
        {
            if (NavMesh.SamplePosition(p, out var h, 0.6f, NavMesh.AllAreas)) return h.position.y;
            if (Physics.Raycast(p + Vector3.up * 1.2f, Vector3.down, out var r, 3f, ~0, QueryTriggerInteraction.Ignore)
                && !r.collider.transform.IsChildOf(transform)) return r.point.y;
            return actual;
        }

        public bool PorMalla { get; private set; }
        NavMeshPath camino;
        Vector3[] ruta;
        int esquina;
        Vector3 destinoRuta;
        float recalcular;

        bool caminando;

        void Girar(Vector3 hacia, float rapidez)
        {
            Vector3 d = hacia - transform.position;
            d.y = 0f;
            if (d.sqrMagnitude < 0.0001f) return;
            transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(d), 1f - Mathf.Exp(-rapidez * Time.deltaTime));
        }

        // animación: los NPC son robots del kit común (AnimadorRobot); el torso suelto queda para NPC antiguos
        void Animar(Accion a)
        {
            if (animador != null)
            {
                caminando = false;   // el animador detecta solo si anda, por cómo se mueve
                switch (a)
                {
                    case Accion.Trabajar: animador.accion = KitComun.AnimadorRobot.Accion.Trabajar; break;
                    case Accion.Entrenar: animador.accion = KitComun.AnimadorRobot.Accion.Entrenar; break;
                    case Accion.Conversar: animador.accion = KitComun.AnimadorRobot.Accion.Conversar; break;
                    default: animador.accion = KitComun.AnimadorRobot.Accion.Reposo; break;
                }
                if (Pausada) { animador.mirarA = MirarA; animador.accion = KitComun.AnimadorRobot.Accion.Conversar; }
                else animador.mirarA = a == Accion.Conversar && pasos.Length > 0 ? pasos[indice].objetivo : null;
                return;
            }
            if (torso == null) return;
            float t = Time.time;
            float inclina = 0f, balanceo = 0f, brazo = 0f;
            if (caminando) { balanceo = Mathf.Sin(t * 6f) * 3f; brazo = Mathf.Sin(t * 6f) * 18f; }
            else if (a == Accion.Trabajar) { inclina = 18f + Mathf.Sin(t * 2.2f) * 6f; brazo = 40f + Mathf.Sin(t * 2.2f) * 20f; }
            else if (a == Accion.Entrenar) { brazo = Mathf.Sin(t * 5f) * 70f; balanceo = Mathf.Sin(t * 5f) * 6f; }
            else if (a == Accion.Conversar) { inclina = Mathf.Sin(t * 1.3f) * 3f; brazo = 10f + Mathf.Sin(t * 1.7f) * 12f; }
            caminando = false;

            torso.localRotation = torsoBase * Quaternion.Euler(inclina, 0f, balanceo);
            if (brazoI != null) brazoI.localRotation = Quaternion.Euler(-brazo, 0f, 0f);
            if (brazoD != null) brazoD.localRotation = Quaternion.Euler(a == Accion.Entrenar ? -Mathf.Abs(brazo) : brazo, 0f, 0f);
        }
    }
}
