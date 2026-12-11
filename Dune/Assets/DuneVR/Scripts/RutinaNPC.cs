using System;
using UnityEngine;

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

        KitComun.AnimadorPersonaje animador;

        void Start()
        {
            animador = GetComponent<KitComun.AnimadorPersonaje>();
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

        /// <summary>Devuelve true al llegar.</summary>
        bool Andar(Vector3 destino)
        {
            Vector3 d = destino - transform.position;
            d.y = 0f;
            if (d.magnitude < 0.15f) return true;
            Girar(destino, 5f);
            transform.position += d.normalized * Mathf.Min(velocidad * Time.deltaTime, d.magnitude);
            caminando = true;
            return false;
        }

        bool caminando;

        void Girar(Vector3 hacia, float rapidez)
        {
            Vector3 d = hacia - transform.position;
            d.y = 0f;
            if (d.sqrMagnitude < 0.0001f) return;
            transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(d), 1f - Mathf.Exp(-rapidez * Time.deltaTime));
        }

        // animación: los NPC son personajes del kit común (AnimadorPersonaje); el torso suelto queda para NPC antiguos
        void Animar(Accion a)
        {
            if (animador != null)
            {
                caminando = false;   // el animador detecta solo si anda, por cómo se mueve
                switch (a)
                {
                    case Accion.Trabajar: animador.accion = KitComun.AnimadorPersonaje.Accion.Trabajar; break;
                    case Accion.Entrenar: animador.accion = KitComun.AnimadorPersonaje.Accion.Entrenar; break;
                    case Accion.Conversar: animador.accion = KitComun.AnimadorPersonaje.Accion.Conversar; break;
                    default: animador.accion = KitComun.AnimadorPersonaje.Accion.Reposo; break;
                }
                if (Pausada) { animador.mirarA = MirarA; animador.accion = KitComun.AnimadorPersonaje.Accion.Conversar; }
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
