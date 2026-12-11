using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Base para lo que se usa con la mano: acercas un mando y aprietas la empuñadura.
    /// Muestra un rótulo de ayuda (hijo "Ayuda") mientras hay una mano cerca.
    /// </summary>
    public abstract class InteraccionMano : MonoBehaviour
    {
        public float radio = 0.35f;
        [Tooltip("Punto que hay que tocar. Si está vacío, el propio objeto.")]
        public Transform punto;
        public GameObject ayuda;

        protected virtual bool Disponible => true;

        protected virtual void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            Vector3 c = punto != null ? punto.position : transform.position;
            bool izq = (j.ManoIzquierda.position - c).sqrMagnitude <= radio * radio;
            bool der = (j.ManoDerecha.position - c).sqrMagnitude <= radio * radio;
            if (ayuda != null) ayuda.SetActive(Disponible && (izq || der));
            if (!Disponible) return;

            if (izq && EntradaVR.Pulsado(XRNode.LeftHand, EntradaVR.Boton.Empunadura)) Hacer(XRNode.LeftHand);
            else if (der && EntradaVR.Pulsado(XRNode.RightHand, EntradaVR.Boton.Empunadura)) Hacer(XRNode.RightHand);
        }

        void Hacer(XRNode mano)
        {
            EntradaVR.Vibrar(mano, 0.4f, 0.08f);
            Usar(mano);
        }

        protected abstract void Usar(XRNode mano);
    }
}
