using UnityEngine;
using UnityEngine.XR;

namespace DuneVR
{
    /// <summary>
    /// Mesa de mapa de la base (README, apartado 1: desde la base se gestionan los viajes entre zonas).
    /// Cada destino es una marca sobre la mesa: acercas la mano, aprietas la empuñadura y viajas con un fundido.
    /// </summary>
    public class MapaViaje : MonoBehaviour
    {
        [System.Serializable]
        public class Destino
        {
            public string nombre;
            public Transform marca;     // en la mesa
            public Transform llegada;   // en el mundo
        }

        public Destino[] destinos = new Destino[0];
        public float radio = 0.09f;
        public TMPro.TMP_Text rotulo;

        int cerca = -1;

        void Update()
        {
            var j = JugadorVR.Instancia;
            if (j == null) return;
            cerca = -1;
            XRNode mano = XRNode.RightHand;
            float mejor = radio * radio;
            for (int i = 0; i < destinos.Length; i++)
            {
                var d = destinos[i];
                if (d.marca == null || d.llegada == null) continue;
                float a = (j.ManoIzquierda.position - d.marca.position).sqrMagnitude;
                float b = (j.ManoDerecha.position - d.marca.position).sqrMagnitude;
                if (a < mejor) { mejor = a; cerca = i; mano = XRNode.LeftHand; }
                if (b < mejor) { mejor = b; cerca = i; mano = XRNode.RightHand; }
            }
            if (rotulo != null) rotulo.text = cerca >= 0 ? destinos[cerca].nombre + "\nEmpuñadura: viajar" : "MAPA DE ARRAKIS";
            if (cerca >= 0 && EntradaVR.Pulsado(mano, EntradaVR.Boton.Empunadura)) Viajar(cerca, mano);
        }

        public void Viajar(int i, XRNode mano = XRNode.RightHand)
        {
            var d = destinos[i];
            EntradaVR.Vibrar(mano, 0.4f, 0.1f);
            System.Action ir = () => JugadorVR.Instancia.LlevarA(d.llegada.position, d.llegada.position + d.llegada.forward);
            if (VelaPantalla.Instancia != null) VelaPantalla.Instancia.FundidoCon(ir);
            else ir();
            GestorPartida.Instancia?.Avisar("Viaje: " + d.nombre);
        }
    }
}
