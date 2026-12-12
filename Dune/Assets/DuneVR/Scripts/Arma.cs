using UnityEngine;
using UnityEngine.XR;
using UnityEngine.XR.Interaction.Toolkit.Interactables;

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
        XRGrabInteractable agarre;
        Vector3 posAnterior, puntoDeAparicion;
        bool movida;

        void Awake()
        {
            rb = GetComponent<Rigidbody>();
            agarre = GetComponent<XRGrabInteractable>();
            posAnterior = transform.position;
        }

        void OnCollisionEnter(Collision colision)
        {
            if (Velocidad <= 1.5f) return;

            var escudo = colision.collider.GetComponentInParent<EscudoHoltzman>();
            if (escudo != null && escudo.Detiene(Velocidad))
            {
                VibrarSiAgarrada(0.45f, 0.06f);
                return;
            }

            var objetivo = colision.collider.GetComponentInParent<RecibeGolpe>();
            if (objetivo == null) return;
            Vector3 punto = colision.contacts.Length > 0 ? colision.contacts[0].point : transform.position;
            Vector3 direccion = (colision.transform.position - transform.position).normalized;
            objetivo.Golpe(punto, direccion, Velocidad * 0.12f, nombre);
            VibrarSiAgarrada(0.35f, 0.05f);
        }

        void VibrarSiAgarrada(float amplitud, float duracion)
        {
            if (agarre == null || !agarre.isSelected) return;
            var interactor = agarre.firstInteractorSelecting;
            bool tieneNodo = ObjetoAgarrable.TryObtenerNodo(interactor, out XRNode nodo);
            ObjetoAgarrable.Vibrar(interactor, tieneNodo, nodo, amplitud, duracion);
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
