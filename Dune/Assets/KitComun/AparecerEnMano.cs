using UnityEngine;

namespace KitComun
{
    /// <summary>
    /// Kit común · ObjetosInteractuables. Hace aparecer un objeto que se puede coger (con XR Grab Interactable)
    /// quieto en el aire, delante de la mano, y lo deja caer con normalidad cuando el jugador lo mueve.
    /// Sirve para la muñeca de Dune, la mochila de Marvel/HTTYD o los hechiceros de Marvel.
    /// Qué objetos existen y desde dónde se sacan lo decide cada juego.
    /// </summary>
    [RequireComponent(typeof(Rigidbody))]
    public class AparecerEnMano : MonoBehaviour
    {
        [Tooltip("Distancia que hay que moverlo para que deje de flotar.")]
        public float distanciaParaSoltar = 0.05f;

        /// <summary>Velocidad medida en el último paso de física (para golpes, lanzamientos, etc.).</summary>
        public float Velocidad { get; private set; }

        Rigidbody rb;
        Vector3 posAnterior, puntoDeAparicion;
        bool movido = true;

        void Awake()
        {
            rb = GetComponent<Rigidbody>();
            posAnterior = transform.position;
        }

        public void Aparecer(Vector3 pos, Quaternion rot)
        {
            gameObject.SetActive(true);
            transform.SetPositionAndRotation(pos, rot);
            rb.linearVelocity = Vector3.zero;
            rb.angularVelocity = Vector3.zero;
            rb.useGravity = false;
            puntoDeAparicion = posAnterior = pos;
            movido = false;
        }

        void FixedUpdate()
        {
            Vector3 p = transform.position;
            Velocidad = (p - posAnterior).magnitude / Time.fixedDeltaTime;
            posAnterior = p;
            if (movido) return;

            if ((p - puntoDeAparicion).sqrMagnitude > distanciaParaSoltar * distanciaParaSoltar)
            {
                movido = true;
                rb.useGravity = true;   // mientras se sujeta, el interactor lo deja cinemático
            }
            else if (!rb.isKinematic)
            {
                rb.linearVelocity = Vector3.zero;
                rb.angularVelocity = Vector3.zero;
            }
        }
    }
}
