using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Botón físico para la mano: se hunde al tocarlo con la punta de la mano robot (o al acercarla y apretar el gatillo)
    /// y vibra. Se usa en la creación de personaje. Sin rayos: se toca, como en First Hand.
    /// </summary>
    public class BotonVR : MonoBehaviour
    {
        public System.Action alPulsar;
        public Transform tapa;
        public float radio = 0.07f;
        public Renderer marca;
        public Material normal, elegido;

        bool dentro;
        float hundido;
        Vector3 tapaBase;

        void Start() { if (tapa != null) tapaBase = tapa.localPosition; }

        public void Elegido(bool si) { if (marca != null) marca.sharedMaterial = si ? elegido : normal; }

        void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            XRNode mano = XRNode.RightHand;
            float d = Mathf.Min(Dist(j.ManoDerecha), Dist(j.ManoIzquierda));
            if (Dist(j.ManoIzquierda) < Dist(j.ManoDerecha)) mano = XRNode.LeftHand;
            bool toca = d < radio;
            bool gatillo = toca && EntradaVR.Pulsado(mano, EntradaVR.Boton.Gatillo);
            if ((toca && !dentro) || gatillo) Pulsar(mano);
            dentro = toca;
            hundido = Mathf.MoveTowards(hundido, toca ? 1f : 0f, Time.deltaTime * 8f);
            if (tapa != null) tapa.localPosition = tapaBase + Vector3.forward * 0.012f * hundido;
        }

        // la punta de los dedos queda unos 12 cm por delante de la pose del mando
        float Dist(Transform m) => (m.position + m.forward * 0.12f - transform.position).magnitude;

        public void Pulsar(XRNode mano = XRNode.RightHand)
        {
            EntradaVR.Vibrar(mano, 0.35f, 0.05f);
            alPulsar?.Invoke();
        }
    }
}
