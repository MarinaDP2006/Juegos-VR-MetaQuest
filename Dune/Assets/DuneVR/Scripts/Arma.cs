using UnityEngine;

namespace DuneVR
{
    /// <summary>
    /// Un arma que se coge con el XR Grab Interactable. Mide su propia velocidad para el muñeco de práctica
    /// y aparece flotando delante de la mano hasta que la coges; después cae con normalidad.
    /// </summary>
    [RequireComponent(typeof(Rigidbody))]
    public class Arma : MonoBehaviour
    {
        public string nombre = "Cuchillo crys";

        public float Velocidad { get; private set; }

        Rigidbody rb;
        Vector3 posAnterior, puntoDeAparicion;
        bool movida;

        void Awake()
        {
            rb = GetComponent<Rigidbody>();
            posAnterior = transform.position;
        }

        /// <summary>La muñeca la llama al sacarla: queda quieta en el aire, al alcance de la mano.</summary>
        public void Aparecer(Vector3 pos, Quaternion rot)
        {
            transform.SetPositionAndRotation(pos, rot);
            rb.linearVelocity = Vector3.zero;
            rb.angularVelocity = Vector3.zero;
            rb.useGravity = false;
            puntoDeAparicion = pos;
            posAnterior = pos;
            movida = false;
            gameObject.SetActive(true);
        }

        void FixedUpdate()
        {
            Vector3 p = transform.position;
            Velocidad = (p - posAnterior).magnitude / Time.fixedDeltaTime;
            posAnterior = p;

            if (!movida && (p - puntoDeAparicion).sqrMagnitude > 0.05f * 0.05f) movida = true;
            // una vez la has cogido, al soltarla vuelve a caer (mientras se sujeta el interactor la deja cinemática)
            if (movida && !rb.isKinematic && !rb.useGravity) rb.useGravity = true;
            else if (!movida && !rb.isKinematic)
            {
                rb.linearVelocity = Vector3.zero;
                rb.angularVelocity = Vector3.zero;
            }
        }
    }
}
